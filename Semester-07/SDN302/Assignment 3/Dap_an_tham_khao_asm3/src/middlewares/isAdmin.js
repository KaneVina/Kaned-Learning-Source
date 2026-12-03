// KhangNPCE181578

const User = require("../models/User");

module.exports = async (req,res, next
) => {
    const user =  await User.findById(req.user.id)
            .populate("role");
    if (!user || user.role.name !== "admin") {
        return res.status(403).json({message: "Admin access only"});
    }
    next();
};
