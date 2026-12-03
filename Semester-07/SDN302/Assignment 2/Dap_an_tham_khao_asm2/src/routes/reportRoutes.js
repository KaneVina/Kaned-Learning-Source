// KhangNPCE181578 - ASS2
const express = require('express');
const ctrl = require('../controllers/reportController')
const router = express.Router();

router.get('/', ctrl.getAllReports);
router.get('/:id', ctrl.getReportById);
router.post('/', ctrl.createReports);
router.put('/:id', ctrl.updateReports);
router.delete('/:id', ctrl.deleteReports);

module.exports = router;