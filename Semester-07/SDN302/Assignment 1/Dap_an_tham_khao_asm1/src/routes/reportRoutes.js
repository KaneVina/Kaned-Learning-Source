//KhangNPCE181578
const express = require('express');
const router = express.Router();
const ctl = require('../controllers/reportController');

router.get('/', ctl.getAllReports);
router.get('/:id', ctl.getReportById);
router.post('/', ctl.createReport);
router.put('/:id', ctl.updateReport);
router.delete('/:id', ctl.deleteReport);

module.exports = router;