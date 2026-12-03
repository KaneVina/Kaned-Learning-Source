// KhangNPCE181578

require("dotenv").config();
const express = require("express");
const connectDB = require("./src/config/db");
const app = express();
connectDB();

// middlewares
app.use(express.json());
// Parse form-urlencoded (form HTML)
app.use(express.urlencoded({ extended: true }));

app.use("/users", require("./src/routes/userRoutes"));
app.use("/reports", require("./src/routes/reportRoutes"));

app.listen(process.env.PORT, () => {
    console.log(
        `Server running on port ${process.env.PORT}`
    );
});
