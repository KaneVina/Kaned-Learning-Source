// KhangNPCE181578 - ASS2
const Report = require('../models/Report');
const User = require('../models/User')

exports.getAllReports = async (req, res) => {
    try {
        const { status, severity, project } = req.query;
        const filter = {};
        if (status) filter.status = status;
        if (severity) filter.severity = severity;
        if (project) filter.project = project;
        const reports = await Report.find(filter);
        res.status(200).json(reports);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};

exports.getReportById = async (req, res) => {
    try {
        const report = await Report.findById(req.params.id);
        if (!report) return res.status(404).json({ message: "The report does not exist." });
        res.status(200).json(report);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};

exports.createReports = async (req, res) => {
    try {
        const report = new Report(req.body);
        await report.save();
        res.status(201).json(report);
    } catch (error) {
        res.status(400).json({ error: error.message });
    }
};

exports.updateReports = async (req, res) => {
    try {
        const updatedReport = await Report.findByIdAndUpdate(req.params.id, req.body, { new: true });
        if (!updatedReport) return res.status(404).json({ message: "The report does not exist." });
        res.status(200).json(updatedReport);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};

exports.deleteReports = async (req, res) => {
    try {
        const deletedReport = await Report.findByIdAndDelete(req.params.id);
        if (!deletedReport) return res.status(404).json({ message: "The report does not exist." });
        res.status(200).json(deletedReport);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};

exports.getReports = async (req, res) => {
    const { status, severity, project } = req.query;
    const filter = {};
    if (status) filter.status = status;
    if (severity) filter.severity = severity;
    if (project) filter.project = project;
    const reports = await Report.find(filter).populate('assignedTo', 'name email');
    const users = await User.find();
    res.render('pages/listReport', { reports, users, query: req.query });
};

exports.createReportForm = async (req, res) => {
    const users = await User.find();
    res.render('pages/createReport', { users });
};

exports.editReportForm = async (req, res) => {
    const report = await Report.findById(req.params.id);
    const users = await User.find();
    res.render('pages/editReport', { report, users });
};

exports.createReport = async (req, res) => {
    await Report.create(req.body);
    res.redirect('/reports');
};

exports.updateReportForm = async (req, res) => {
    await Report.findByIdAndUpdate(req.params.id, req.body);
    res.redirect('/reports');
};

exports.deleteReportForm = async (req, res) => {
    await Report.findByIdAndDelete(req.params.id);
    res.redirect('/reports');
};