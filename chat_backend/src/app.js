const express = require("express");
const cors = require("cors");

const connectDB = require("./config/db");

const authRoutes = require("./routes/authRoutes");
const messageRoutes = require("./routes/messageRoutes");
const groupRoutes = require("./routes/groupRoutes");




const app = express();

// 🔌 Connect MongoDB
connectDB();

// 🌐 Middlewares
app.use(cors());
app.use(express.json());

// 🛣️ Routes
app.use("/api/auth", authRoutes);
app.use("/api/messages", messageRoutes);
app.use("/api/group", groupRoutes);

// 🧪 Test route
app.get("/", (req, res) => {
  res.send("API is running...");
});

const userRoutes = require("./routes/userRoutes");
app.use("/api/user", userRoutes);


module.exports = app;
