const Group = require("../models/Group");

/* ============ CREATE GROUP ============ */
exports.createGroup = async (req, res) => {
  try {
    const { name, adminId, members } = req.body;

    const group = await Group.create({
      name,
      admin: adminId,
      members: [adminId, ...members],
    });

    res.json({ success: true, group });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

/* ============ GET MY GROUPS ============ */
exports.getMyGroups = async (req, res) => {
  try {
    const userId = req.params.userId;

    const groups = await Group.find({
      members: userId,
    });

    res.json({ success: true, groups });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};
