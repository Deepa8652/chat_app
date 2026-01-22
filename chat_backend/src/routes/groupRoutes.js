const express = require("express");
const router = express.Router();
const { createGroup, getMyGroups } = require("../controllers/groupController");

router.post("/create", createGroup);
router.get("/my/:userId", getMyGroups);

module.exports = router;
