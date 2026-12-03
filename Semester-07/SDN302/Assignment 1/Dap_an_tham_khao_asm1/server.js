//KhangNPCE181578
const dotenv = require("dotenv");
dotenv.config();


const express = require("express");
const app = express();
const reportRoutes = require("./src/routes/reportRoutes");
const connectDB = require("./src/config/db");

app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use("/api/reports", reportRoutes);

connectDB();

//Thi chú ý đổi tên port lại
const PORT = process.env.PORT || 8000;
app.listen(PORT, () => {
  console.log(`Server is running on port ${PORT}`);
});
