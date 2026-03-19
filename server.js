// ============================================================
// Spot Counselling Portal – Server Entry Point
// Uttarakhand Government Institute of Polytechnic, Bazpur
// ============================================================

require('dotenv').config();

const express        = require('express');
const session        = require('express-session');
const flash          = require('connect-flash');
const helmet         = require('helmet');
const cors           = require('cors');
const rateLimit      = require('express-rate-limit');
const fileUpload     = require('express-fileupload');
const methodOverride = require('method-override');
const path           = require('path');
const fs             = require('fs');
const moment         = require('moment');

const app = express();

// ── Ensure upload directories exist ──────────────────────────
['uploads/photos','uploads/documents','uploads/notices','uploads/receipts','uploads/qrcodes'].forEach(dir => {
    const full = path.join(__dirname, dir);
    if (!fs.existsSync(full)) fs.mkdirSync(full, { recursive: true });
});

// ── Security middleware ───────────────────────────────────────
app.use(helmet({
    contentSecurityPolicy: false,   // Disabled to allow CDN resources
    crossOriginEmbedderPolicy: false
}));
app.use(cors());

// ── Rate Limiting ─────────────────────────────────────────────
const generalLimiter = rateLimit({
    windowMs: 15 * 60 * 1000,
    max: 200,
    message: 'Too many requests. Please try again after 15 minutes.',
    standardHeaders: true,
    legacyHeaders: false
});
const authLimiter = rateLimit({
    windowMs: 15 * 60 * 1000,
    max: 20,
    message: 'Too many login attempts. Please try again after 15 minutes.',
    standardHeaders: true,
    legacyHeaders: false
});
app.use(generalLimiter);
app.use('/student/login', authLimiter);
app.use('/admin/login', authLimiter);

// ── View Engine ───────────────────────────────────────────────
app.set('view engine', 'ejs');
app.set('views', path.join(__dirname, 'views'));

// ── Body Parsers ──────────────────────────────────────────────
app.use(express.urlencoded({ extended: true, limit: '20mb' }));
app.use(express.json({ limit: '20mb' }));
app.use(methodOverride('_method'));

// ── File Upload ───────────────────────────────────────────────
app.use(fileUpload({
    limits: { fileSize: 5 * 1024 * 1024 },   // 5 MB
    abortOnLimit: true,
    useTempFiles: false,
    safeFileNames: true,
    preserveExtension: true
}));

// ── Static Files ──────────────────────────────────────────────
app.use(express.static(path.join(__dirname, 'public')));
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// ── Sessions ──────────────────────────────────────────────────
app.use(session({
    secret: process.env.SESSION_SECRET || 'ugip-bazpur-secret-2025-change-in-production',
    resave: false,
    saveUninitialized: false,
    cookie: {
        secure: process.env.NODE_ENV === 'production',
        httpOnly: true,
        maxAge: 24 * 60 * 60 * 1000   // 24 hours
    }
}));

// ── Flash Messages ────────────────────────────────────────────
app.use(flash());

// ── Global Template Variables ─────────────────────────────────
app.use((req, res, next) => {
    res.locals.moment         = moment;
    res.locals.currentPath    = req.path;
    res.locals.sessionStudent = req.session.student || null;
    res.locals.sessionAdmin   = req.session.admin   || null;
    next();
});

// ── Routes ────────────────────────────────────────────────────
const publicRoutes  = require('./routes/public');
const studentRoutes = require('./routes/student');
const adminRoutes   = require('./routes/admin');

app.use('/', publicRoutes);
app.use('/student', studentRoutes);
app.use('/admin', adminRoutes);

// ── 404 Handler ───────────────────────────────────────────────
app.use((req, res) => {
    res.status(404).render('error', {
        message: `Page not found: ${req.originalUrl}`
    });
});

// ── Global Error Handler ──────────────────────────────────────
app.use((err, req, res, next) => {
    console.error('Unhandled error:', err.stack || err.message);
    const status = err.status || 500;
    res.status(status).render('error', {
        message: process.env.NODE_ENV === 'production'
            ? 'Something went wrong. Please try again.'
            : (err.message || 'Internal server error')
    });
});

// ── Start Server ──────────────────────────────────────────────
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
    console.log('');
    console.log('╔══════════════════════════════════════════════════════╗');
    console.log('║   UGIP Bazpur – Spot Counselling Portal              ║');
    console.log('║   Uttarakhand Government Institute of Polytechnic    ║');
    console.log('╠══════════════════════════════════════════════════════╣');
    console.log(`║   Server running at: http://localhost:${PORT}           ║`);
    console.log(`║   Environment:       ${(process.env.NODE_ENV || 'development').padEnd(30)}║`);
    console.log('╠══════════════════════════════════════════════════════╣');
    console.log('║   Admin Login:  /admin/login                         ║');
    console.log('║   Username:     admin                                ║');
    console.log('║   Password:     Admin@123                            ║');
    console.log('╚══════════════════════════════════════════════════════╝');
    console.log('');
});

module.exports = app;
