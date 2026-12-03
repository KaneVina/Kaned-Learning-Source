// KhangNPCE181578

const express = require("express");
const router = express.Router();

const {
    register,
    login,
    getUsers
} = require("../controllers/userController");

const auth = require("../middlewares/auth");

const isAdmin = require("../middlewares/isAdmin");

router.post("/signup", register);

router.post("/signin", login);

router.get("/", auth, isAdmin, getUsers);

module.exports = router;
