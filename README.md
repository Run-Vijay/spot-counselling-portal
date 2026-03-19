# Spot Counselling Portal
### Uttarakhand Government Institute of Polytechnic, Bazpur

---

## 🚀 Quick Setup Guide

### Prerequisites
- Node.js v18+
- MySQL 8.0+
- Internet connection (for Razorpay & CDN assets)

---

## Step 1 – Clone / Extract the Project

```bash
cd spot-counselling-portal
```

---

## Step 2 – Install Dependencies

```bash
npm install
```

---

## Step 3 – Configure Environment Variables

```bash
cp .env.example .env
```

Edit `.env` with your settings:

```env
PORT=3000
NODE_ENV=development

# MySQL Database
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=your_mysql_password
DB_NAME=spot_counselling

# Session (use a long random string)
SESSION_SECRET=your_super_secret_key_here

# Razorpay (get from https://dashboard.razorpay.com)
RAZORPAY_KEY_ID=rzp_test_xxxxxxxxxxxx
RAZORPAY_KEY_SECRET=your_razorpay_secret

# Registration Fee
REGISTRATION_FEE=200
```

---

## Step 4 – Setup MySQL Database

```bash
mysql -u root -p < database.sql
```

Or manually:
```sql
mysql -u root -p
source /path/to/database.sql
```

---

## Step 5 – Run the Application

**Development:**
```bash
npm run dev
```

**Production:**
```bash
npm start
```

---

## Access URLs

| Page | URL |
|------|-----|
| Home | http://localhost:3000 |
| Apply | http://localhost:3000/apply |
| Student Login | http://localhost:3000/student/login |
| Admin Login | http://localhost:3000/admin/login |

---

## Default Admin Credentials

| Field | Value |
|-------|-------|
| Username | `admin` |
| Password | `Admin@123` |

> ⚠️ **Change the password immediately after first login in production!**

---

## Features Implemented

### Student Module
- ✅ Multi-step registration form with document upload
- ✅ Application ID format: GPIB-YYYY-XXXXXX
- ✅ Razorpay payment integration (UPI / Card / Net Banking)
- ✅ PDF receipt auto-generation after payment
- ✅ Student login (Application ID + DOB)
- ✅ Dashboard: status, payment, merit rank, seat allotment
- ✅ Seat confirmation
- ✅ Receipt download
- ✅ Allotment letter download

### Admin Module
- ✅ Secure admin login with bcrypt
- ✅ Dashboard with live stats
- ✅ Applications list with search & filter
- ✅ Application approval / rejection
- ✅ Document verification (approve/reject with reason)
- ✅ Merit list generation & publish
- ✅ Automatic seat allotment (JEECUP rank + category + preferences)
- ✅ Seat allotment letter PDF generation
- ✅ Notice management (year-wise, with attachments)
- ✅ Course & seat matrix management
- ✅ Counselling year management (set active year)
- ✅ Payment records with receipt download
- ✅ QR code generation & print for /apply page
- ✅ Excel export: applications, merit list, seat allotment

### Security
- ✅ Session-based authentication
- ✅ bcrypt password hashing
- ✅ Rate limiting (200 req/15min general, 20 req/15min for auth)
- ✅ Helmet security headers
- ✅ File type & size validation
- ✅ Input sanitization via parameterized queries (mysql2)

---

## Directory Structure

```
spot-counselling-portal/
├── server.js              # Entry point
├── database.sql           # Database schema + seed data
├── .env.example           # Environment template
├── package.json
├── config/
│   └── database.js        # MySQL connection pool
├── controllers/
│   ├── studentController.js
│   ├── adminController.js
│   └── publicController.js
├── routes/
│   ├── public.js
│   ├── student.js
│   └── admin.js
├── middleware/
│   ├── auth.js            # Session auth guards
│   └── upload.js          # File upload handler
├── utils/
│   ├── helpers.js         # App ID gen, QR, pagination
│   ├── pdfGenerator.js    # PDFKit receipt & allotment letter
│   └── excelExport.js     # ExcelJS exports
├── views/
│   ├── home.ejs
│   ├── about.ejs
│   ├── courses.ejs
│   ├── merit-list.ejs
│   ├── error.ejs
│   ├── partials/
│   │   ├── navbar.ejs
│   │   ├── footer.ejs
│   │   ├── admin-sidebar.ejs
│   │   └── admin-topbar.ejs
│   ├── student/
│   │   ├── apply.ejs
│   │   ├── login.ejs
│   │   ├── payment.ejs
│   │   ├── success.ejs
│   │   └── dashboard.ejs
│   └── admin/
│       ├── login.ejs
│       ├── dashboard.ejs
│       ├── applications.ejs
│       ├── view-application.ejs
│       ├── notices.ejs
│       ├── courses.ejs
│       ├── years.ejs
│       ├── merit-list.ejs
│       ├── seat-allotment.ejs
│       ├── payments.ejs
│       └── qr-code.ejs
├── public/
│   ├── css/
│   │   ├── style.css
│   │   └── admin.css
│   └── js/
│       ├── main.js
│       └── admin.js
└── uploads/
    ├── photos/
    ├── documents/
    ├── notices/
    ├── receipts/
    └── qrcodes/
```

---

## Courses & Seats

| Course | Code | Total | GEN | OBC | SC | ST | EWS |
|--------|------|-------|-----|-----|----|----|-----|
| Computer Science Engineering | CSE | 30 | 15 | 8 | 4 | 1 | 2 |
| Mechanical Engineering | ME | 60 | 30 | 16 | 8 | 2 | 4 |
| Civil Engineering | CE | 60 | 30 | 16 | 8 | 2 | 4 |
| Diploma Pharmacy | DP | 60 | 30 | 16 | 8 | 2 | 4 |

---

## Razorpay Setup

1. Sign up at https://dashboard.razorpay.com
2. Go to Settings → API Keys
3. Generate Test/Live keys
4. Add to `.env`:
   ```
   RAZORPAY_KEY_ID=rzp_test_...
   RAZORPAY_KEY_SECRET=...
   ```

---

## Production Checklist

- [ ] Change `SESSION_SECRET` to a long random string
- [ ] Change admin password from `Admin@123`
- [ ] Set `NODE_ENV=production`
- [ ] Use Live Razorpay keys
- [ ] Setup HTTPS / reverse proxy (Nginx)
- [ ] Setup regular database backups
- [ ] Configure firewall (open port 80/443 only)

---

## Support

- **Phone:** 9760313466  
- **Email:** gpbazpur@gmail.com  
- **Institute:** UGIP Bazpur, Udham Singh Nagar, Uttarakhand
