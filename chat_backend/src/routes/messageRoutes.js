const express = require("express");
const router = express.Router();

const {
  getMessages,
  getGroupMessages,
} = require("../controllers/messageController");



// group chat history
router.get("/group/:groupId", getGroupMessages);

// 1-1 chat history
router.get("/:user1/:user2", getMessages);

module.exports = router;
