-- ============================================================
-- Spot Counselling Portal - Database Schema
-- Uttarakhand Government Institute of Polytechnic, Bazpur
-- ============================================================

CREATE DATABASE IF NOT EXISTS spot_counselling CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE spot_counselling;

-- ============================================================
-- COUNSELLING YEARS
-- ============================================================
CREATE TABLE counselling_years (
    id INT AUTO_INCREMENT PRIMARY KEY,
    year VARCHAR(10) NOT NULL UNIQUE,
    is_active TINYINT(1) DEFAULT 0,
    registration_start DATE,
    registration_end DATE,
    counselling_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- COURSES & SEAT MATRIX
-- ============================================================
CREATE TABLE courses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    course_code VARCHAR(20) NOT NULL UNIQUE,
    course_name VARCHAR(200) NOT NULL,
    total_seats INT NOT NULL DEFAULT 0,
    gen_seats INT DEFAULT 0,
    obc_seats INT DEFAULT 0,
    sc_seats INT DEFAULT 0,
    st_seats INT DEFAULT 0,
    ews_seats INT DEFAULT 0,
    filled_seats INT DEFAULT 0,
    is_active TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ============================================================
-- ADMINS
-- ============================================================
CREATE TABLE admins (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    full_name VARCHAR(100),
    email VARCHAR(100),
    role ENUM('superadmin','admin','verifier') DEFAULT 'admin',
    is_active TINYINT(1) DEFAULT 1,
    last_login TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- STUDENTS / APPLICATIONS
-- ============================================================
CREATE TABLE students (
    id INT AUTO_INCREMENT PRIMARY KEY,
    application_id VARCHAR(30) NOT NULL UNIQUE,
    counselling_year_id INT NOT NULL,

    -- Personal Details
    full_name VARCHAR(150) NOT NULL,
    father_name VARCHAR(150) NOT NULL,
    mother_name VARCHAR(150),
    date_of_birth DATE NOT NULL,
    gender ENUM('Male','Female','Other') NOT NULL,
    mobile VARCHAR(15) NOT NULL,
    email VARCHAR(100),
    address TEXT,
    district VARCHAR(100),
    state VARCHAR(100) DEFAULT 'Uttarakhand',

    -- Academic Details
    jeecup_roll_no VARCHAR(30),
    jeecup_rank INT,
    category ENUM('GEN','OBC','SC','ST','EWS') NOT NULL DEFAULT 'GEN',
    sub_category VARCHAR(50),
    is_pwd TINYINT(1) DEFAULT 0,
    marks_10th DECIMAL(5,2),
    board_10th VARCHAR(100),
    passing_year_10th YEAR,

    -- Course Preferences (up to 4)
    preference_1 INT,
    preference_2 INT,
    preference_3 INT,
    preference_4 INT,

    -- Document Paths
    photo_path VARCHAR(500),
    marksheet_path VARCHAR(500),
    category_cert_path VARCHAR(500),
    rank_card_path VARCHAR(500),
    other_doc_path VARCHAR(500),

    -- Status
    application_status ENUM('pending','approved','rejected','waitlisted') DEFAULT 'pending',
    doc_verification_status ENUM('pending','verified','rejected') DEFAULT 'pending',
    doc_rejection_reason TEXT,
    admin_remarks TEXT,

    -- Application meta
    ip_address VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY (counselling_year_id) REFERENCES counselling_years(id),
    FOREIGN KEY (preference_1) REFERENCES courses(id),
    FOREIGN KEY (preference_2) REFERENCES courses(id),
    FOREIGN KEY (preference_3) REFERENCES courses(id),
    FOREIGN KEY (preference_4) REFERENCES courses(id),

    INDEX idx_app_id (application_id),
    INDEX idx_dob (date_of_birth),
    INDEX idx_rank (jeecup_rank),
    INDEX idx_year (counselling_year_id)
);

-- ============================================================
-- PAYMENTS
-- ============================================================
CREATE TABLE payments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    application_id VARCHAR(30) NOT NULL,
    razorpay_order_id VARCHAR(100),
    razorpay_payment_id VARCHAR(100),
    razorpay_signature VARCHAR(500),
    amount DECIMAL(10,2) NOT NULL DEFAULT 200.00,
    currency VARCHAR(10) DEFAULT 'INR',
    status ENUM('created','pending','paid','failed','refunded') DEFAULT 'created',
    payment_method VARCHAR(50),
    receipt_path VARCHAR(500),
    paid_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY (student_id) REFERENCES students(id),
    INDEX idx_order (razorpay_order_id),
    INDEX idx_payment (razorpay_payment_id)
);

-- ============================================================
-- MERIT LIST
-- ============================================================
CREATE TABLE merit_list (
    id INT AUTO_INCREMENT PRIMARY KEY,
    counselling_year_id INT NOT NULL,
    student_id INT NOT NULL,
    merit_rank INT,
    category ENUM('GEN','OBC','SC','ST','EWS') NOT NULL,
    jeecup_rank INT,
    is_published TINYINT(1) DEFAULT 0,
    generated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (counselling_year_id) REFERENCES counselling_years(id),
    FOREIGN KEY (student_id) REFERENCES students(id),
    UNIQUE KEY unique_student_year (student_id, counselling_year_id)
);

-- ============================================================
-- SEAT ALLOTMENT
-- ============================================================
CREATE TABLE seat_allotments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    counselling_year_id INT NOT NULL,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    category ENUM('GEN','OBC','SC','ST','EWS') NOT NULL,
    allotment_status ENUM('allotted','confirmed','cancelled','forfeited') DEFAULT 'allotted',
    allotment_letter_path VARCHAR(500),
    confirmed_at TIMESTAMP NULL,
    cancelled_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY (counselling_year_id) REFERENCES counselling_years(id),
    FOREIGN KEY (student_id) REFERENCES students(id),
    FOREIGN KEY (course_id) REFERENCES courses(id),
    UNIQUE KEY unique_student_allotment (student_id, counselling_year_id)
);

-- ============================================================
-- NOTICES
-- ============================================================
CREATE TABLE notices (
    id INT AUTO_INCREMENT PRIMARY KEY,
    counselling_year_id INT,
    title VARCHAR(300) NOT NULL,
    description TEXT,
    file_path VARCHAR(500),
    file_type VARCHAR(50),
    is_active TINYINT(1) DEFAULT 1,
    is_important TINYINT(1) DEFAULT 0,
    posted_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY (counselling_year_id) REFERENCES counselling_years(id),
    FOREIGN KEY (posted_by) REFERENCES admins(id)
);

-- ============================================================
-- SEED DATA
-- ============================================================

-- Default Admin (password: Admin@123)
INSERT INTO admins (username, password, full_name, email, role) VALUES
('admin', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TiGniYEtWMEA.pn8rJGF0bRIr3Ey', 'System Administrator', 'gpbazpur@gmail.com', 'superadmin');

-- Active Counselling Year
INSERT INTO counselling_years (year, is_active, registration_start, registration_end, counselling_date) VALUES
('2025', 1, '2025-06-01', '2025-07-31', '2025-08-15');

-- Courses
INSERT INTO courses (course_code, course_name, total_seats, gen_seats, obc_seats, sc_seats, st_seats, ews_seats) VALUES
('CSE', 'Computer Science Engineering', 30, 15, 8, 4, 1, 2),
('ME', 'Mechanical Engineering', 60, 30, 16, 8, 2, 4),
('CE', 'Civil Engineering', 60, 30, 16, 8, 2, 4),
('DP', 'Diploma Pharmacy', 60, 30, 16, 8, 2, 4);
