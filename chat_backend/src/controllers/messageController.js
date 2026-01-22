const Message = require("../models/Message");

/* ================= GET 1-1 CHAT HISTORY ================= */
exports.getMessages = async (req, res) => {
  try {
    const { user1, user2 } = req.params;

    const messages = await Message.find({
      $or: [
        { sender: user1, receiver: user2 },
        { sender: user2, receiver: user1 },
      ],
    }).sort({ createdAt: 1 });

    res.json({ success: true, messages });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

/* ================= GET GROUP CHAT HISTORY ================= */
const mongoose = require("mongoose");

exports.getGroupMessages = async (req, res) => {
  try {
    const { groupId } = req.params;

    console.log("📜 Fetching group history for:", groupId);

    const messages = await Message.find({
      group: new mongoose.Types.ObjectId(groupId),   // 🔥 THIS IS THE FIX
    }).sort({ createdAt: 1 });

    console.log("📦 Found messages:", messages.length);

    res.json({
      success: true,
      messages: messages || [],
    });

  } catch (err) {
    console.error("❌ Group history error:", err);
    res.status(500).json({
      success: false,
      messages: [],
    });
  }
};
