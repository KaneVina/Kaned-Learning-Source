// KhangNPCE181578 - ASS2
const express = require('express');
const ctrl = require('../controllers/userController')
const router = express.Router();

router.get('/', ctrl.getAllUsers);
router.get('/:id', ctrl.getUserById);
router.post('/', ctrl.createUsers);
router.put('/:id', ctrl.updateUser);
router.delete('/:id', ctrl.deleteUser);

module.exports = router;