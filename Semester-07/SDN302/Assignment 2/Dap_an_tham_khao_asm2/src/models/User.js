// KhangNPCE181578 - ASS2
const mongoose = require('mongoose');
const userSchema = mongoose.Schema(
    {
        name: {
            type: String, required: true
        },
        email: {
            type: String, required: true, unique: true
        },
        createdAt: {
            type: Date, default: Date.now
        }
    }
)

const User = mongoose.model('User', userSchema);
module.exports = User;