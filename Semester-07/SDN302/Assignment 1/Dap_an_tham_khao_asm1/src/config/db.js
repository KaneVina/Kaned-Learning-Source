//KhangNPCE181578
const mongoose = require('mongoose');

const connectDB = async () => {
  try {
    // Lấy URI từ biến môi trường .env
    await mongoose.connect(process.env.MONGODB_URI);
    console.log('Kết nối database thành công!');
  } catch (error) {
    console.error('Lỗi kết nối database:', error);
    process.exit(1);
  }
};

module.exports = connectDB;