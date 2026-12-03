// KhangNPCE181578
const Report = require("../models/Report");

exports.getReports =
    async (req, res) => {
        const reports = await Report.find({assignedTo: req.user.id})
            .populate(
                "assignedTo",
                "_id username email"
            );

        res.status(200).json(reports);
    };
