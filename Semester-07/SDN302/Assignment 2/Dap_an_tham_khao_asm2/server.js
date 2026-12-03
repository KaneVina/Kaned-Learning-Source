// KhangNPCE181578 - ASS2
const express = require('express');
const connectDB = require('./src/config/db')
const path = require('path');
const dotenv = require('dotenv');
dotenv.config();

const reportRoutes = require('./src/routes/reportRoutes');
const userRoutes = require('./src/routes/userRoutes');
const reportCtrl = require('./src/controllers/reportController');
const userCtrl = require('./src/controllers/userController');

const app = express();

// middlewares
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// EJS
app.set('view engine', 'ejs');
app.set('views', path.join(__dirname, 'src', 'views'));

// Connect DB
connectDB();

// Routes
app.use('/api/reports', reportRoutes);
app.use('/api/users', userRoutes);
app.get('/', (req, res) => res.redirect('/reports'));
app.get('/reports', reportCtrl.getReports);
app.get('/reports/create', reportCtrl.createReportForm);
app.post('/reports/create', reportCtrl.createReport);
app.get('/reports/edit/:id', reportCtrl.editReportForm);
app.post('/reports/edit/:id', reportCtrl.updateReportForm);
app.post('/reports/delete/:id', reportCtrl.deleteReportForm);
app.get('/users', userCtrl.getUsers);
app.get('/users/create', userCtrl.createUserForm);
app.post('/users/create', userCtrl.createUser);
app.get('/users/edit/:id', userCtrl.editUserForm);
app.post('/users/edit/:id', userCtrl.updateUserForm);
app.post('/users/delete/:id', userCtrl.deleteUserForm);


//ĐI THI NHỚ ĐỔI PORT THEO ĐỀ .ENV
const PORT = process.env.PORT || 8000;
app.listen(PORT, () => {
    console.log(`Server is running on http://localhost:${PORT}`)
})