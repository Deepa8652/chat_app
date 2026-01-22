const User = require("../models/User");

exports.getAllUsers = async (req, res) => {
  try {
    const myId = req.params.myId;

    const users = await User.find({ _id: { $ne: myId } }).select(
      "_id name username email"
    );

    res.json({ success: true, users });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};
