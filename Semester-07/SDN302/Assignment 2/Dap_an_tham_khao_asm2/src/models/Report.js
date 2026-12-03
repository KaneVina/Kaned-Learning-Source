// KhangNPCE181578 - ASS2
const mongoose = require('mongoose');
const reportSchema = new mongoose.Schema(
    {
        title: {
            type: String, required: true, trim: true,
        },
        description: {
            type: String, required: true,
        },
        severity: {
            type: String, enum: ["low", "medium", "high"], default: "low",
        },
        status: {
            type: String, enum: ["open", "in-progress", "resolved", "closed"], default: "open",
        },
        project: {
            type: String,
        },
        assignedTo: {
            type: mongoose.Schema.Types.ObjectId,
            ref: 'User',
            required: true
        }
    },
    {
        timestamps: true,
    }
);

const Report = mongoose.model("Report", reportSchema);
module.exports = Report;