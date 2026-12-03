// KhangNPCE181578 - ASS2
const User = require('../models/User')

exports.getAllUsers = async (req, res) => {
    try {
        const users = await User.find()
        res.status(200).json(users);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
}

exports.getUserById = async (req, res) => {
    try {
        const user = await User.findById(req.params.id);
        if (!user) return res.status(404).json({ message: "The user does not exist." });
        res.status(200).json(user);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
}

exports.createUsers = async (req, res) => {
    try {
        const users = new User(req.body);
        await users.save();
        res.status(201).json(users);
    } catch (error) {
        res.status(400).json({ error: error.message });
    }
};

exports.updateUser = async (req, res) => {
    try {
        const updatedUser = await User.findByIdAndUpdate(req.params.id, req.body, { new: true });
        if (!updatedUser) return res.status(404).json({ message: "The user does not exist." });
        res.status(200).json(updatedUser);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
}

exports.deleteUser = async (req, res) => {
    try {
        const deletedUser = await User.findByIdAndDelete(req.params.id);
        if (!deletedUser) return res.status(404).json({ message: "The user does not exist." });
        res.status(200).json(deletedUser);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
}

// Render EJS
exports.getUsers = async (req, res) => {
    const users = await User.find();
    res.render('pages/listUser', { users });
};

exports.createUserForm = async (req, res) => {
    res.render('pages/createUser');
};

exports.editUserForm = async (req, res) => {
    const user = await User.findById(req.params.id);
    res.render('pages/editUser', { user });
};

// API for HTML
exports.createUser = async (req, res) => {
    await User.create(req.body);
    res.redirect('/users');
};

exports.updateUserForm = async (req, res) => {
    await User.findByIdAndUpdate(req.params.id, req.body);
    res.redirect('/users');
};

exports.deleteUserForm = async (req, res) => {
    await User.findByIdAndDelete(req.params.id);
    res.redirect('/users');
};