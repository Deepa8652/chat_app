require("dotenv").config();

const http = require("http");
const app = require("./src/app");
const { Server } = require("socket.io");
const mongoose = require("mongoose");
const Message = require("./src/models/Message");
const User = require("./src/models/User");
const Group = require("./src/models/Group");
const admin = require("./src/services/firebase");

// ================= DB CONNECT =================
mongoose.connect(process.env.MONGO_URI)
  .then(() => console.log("✅ MongoDB connected in socket server"))
  .catch(err => console.error("❌ MongoDB socket connection error:", err));

const server = http.createServer(app);

/* ================= SOCKET.IO ================= */
const io = new Server(server, {
  cors: {
    origin: "*",
    methods: ["GET", "POST"],
  },
});

// ================= TRACKING MAPS =================
const onlineUsers = new Map();      // userId -> socketId
const userActiveChat = new Map();   // userId -> chatId or groupId

io.on("connection", (socket) => {
  console.log("🔌 User connected:", socket.id);

  // ================= JOIN =================
  socket.on("join", (userId) => {
    socket.userId = userId;
    onlineUsers.set(userId, socket.id);
    socket.join(userId);
    console.log("🟢 User online:", userId);
  });

  // ================= ACTIVE CHAT =================
  socket.on("active_chat", (chatId) => {
    if (socket.userId) {
      userActiveChat.set(socket.userId, chatId);
      console.log("👀 User", socket.userId, "viewing", chatId);
    }
  });

  socket.on("clear_active_chat", () => {
    if (socket.userId) {
      userActiveChat.delete(socket.userId);
      console.log("❌ User left chat:", socket.userId);
    }
  });

  // ================= JOIN GROUP =================
  socket.on("join_group", (groupId) => {
    socket.join(groupId);
    console.log("👥 User joined group:", groupId);
  });

  // ================= 1-1 MESSAGE =================
  socket.on("send_message", async (data, callback) => {
    try {
      const { senderId, receiverId, text } = data;

      const msg = await Message.create({
        sender: senderId,
        receiver: receiverId,
        text,
        status: "sent",
      });

      // send via socket if online
      const receiverSocket = onlineUsers.get(receiverId);
      if (receiverSocket) {
        io.to(receiverSocket).emit("receive_message", msg);
      }

      // decide push
      const receiverActive = userActiveChat.get(receiverId);
      const shouldPush = !receiverSocket || receiverActive !== senderId;

      if (shouldPush) {
        const receiverUser = await User.findById(receiverId);
        if (receiverUser?.fcmToken) {
          await admin.messaging().send({
            token: receiverUser.fcmToken,
            notification: {
              title: "New Message",
              body: text,
            },
          });
        }
      }

      callback({ success: true, message: msg });

    } catch (err) {
      console.error("❌ Send message error:", err);
      callback({ success: false });
    }
  });

  // ================= GROUP MESSAGE =================
  socket.on("send_group_message", async (data, callback) => {
    try {
      const { senderId, groupId, text } = data;

      const msg = await Message.create({
        sender: senderId,
        group: groupId,
        text,
        status: "sent",
      });

      const group = await Group.findById(groupId);

      for (let memberId of group.members) {
        const member = memberId.toString();
        if (member === senderId) continue;

        const socketId = onlineUsers.get(member);
        const activeChat = userActiveChat.get(member);

        if (socketId) {
          io.to(socketId).emit("receive_group_message", msg);
        }

        const shouldPush = !socketId || activeChat !== groupId;

        if (shouldPush) {
          const user = await User.findById(member);
          if (user?.fcmToken) {
            await admin.messaging().send({
              token: user.fcmToken,
              notification: {
                title: "New Group Message",
                body: text,
              },
            });
          }
        }
      }

      callback({ success: true, message: msg });

    } catch (err) {
      console.error("❌ Send group message error:", err);
      callback({ success: false });
    }
  });

  socket.on("disconnect", () => {
    if (socket.userId) {
      onlineUsers.delete(socket.userId);
      userActiveChat.delete(socket.userId);
      console.log("🔴 User offline:", socket.userId);
    }
  });
});

const PORT = process.env.PORT || 5000;
server.listen(PORT, "0.0.0.0", () => {
  console.log("🚀 Server running on port " + PORT);
});
