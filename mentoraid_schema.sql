-- MentorAid Database Schema
-- MySQL 8.0+ compatible

CREATE DATABASE IF NOT EXISTS mentoraid CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE mentoraid;

-- 1. users table - Stores login and basic profile information for all user types
CREATE TABLE users (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('student', 'mentor', 'admin') NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    phone VARCHAR(20),
    profile_pic VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_role (role)
) ENGINE=InnoDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 2. student_profiles table - Additional details for students
CREATE TABLE student_profiles (
    student_id INT UNSIGNED PRIMARY KEY,
    student_number VARCHAR(20) UNIQUE NOT NULL,
    program VARCHAR(100),
    year_of_study TINYINT UNSIGNED,
    date_of_birth DATE,
    gender ENUM('M', 'F', 'other'),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 3. mentor_profiles table - Additional details for mentors/counsellors
CREATE TABLE mentor_profiles (
    mentor_id INT UNSIGNED PRIMARY KEY,
    employee_id VARCHAR(20) UNIQUE,
    qualifications TEXT,
    bio TEXT,
    years_experience TINYINT UNSIGNED,
    is_available BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (mentor_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 4. specializations table - Lookup table for mentor specializations
CREATE TABLE specializations (
    id TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 5. mentor_specializations table - Many-to-many relationship between mentors and specializations
CREATE TABLE mentor_specializations (
    mentor_id INT UNSIGNED,
    specialization_id TINYINT UNSIGNED,
    PRIMARY KEY (mentor_id, specialization_id),
    FOREIGN KEY (mentor_id) REFERENCES mentor_profiles(mentor_id) ON DELETE CASCADE,
    FOREIGN KEY (specialization_id) REFERENCES specializations(id) ON DELETE CASCADE
) ENGINE=InnoDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 6. availability table - Mentor availability slots (recurring weekly schedule)
CREATE TABLE availability (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    mentor_id INT UNSIGNED NOT NULL,
    day_of_week TINYINT UNSIGNED NOT NULL, -- 0=Monday, 6=Sunday
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    is_booked BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (mentor_id) REFERENCES mentor_profiles(mentor_id) ON DELETE CASCADE,
    INDEX idx_mentor_day (mentor_id, day_of_week)
) ENGINE=InnoDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 7. appointments table - Sessions booked between students and mentors
CREATE TABLE appointments (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    student_id INT UNSIGNED NOT NULL,
    mentor_id INT UNSIGNED NOT NULL,
    appointment_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    status ENUM('pending', 'confirmed', 'completed', 'cancelled') DEFAULT 'pending',
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (mentor_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_student_id (student_id),
    INDEX idx_mentor_id (mentor_id),
    INDEX idx_status (status),
    INDEX idx_appointment_date (appointment_date),
    INDEX idx_mentor_status (mentor_id, status)
) ENGINE=InnoDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 8. session_notes table - Private notes added by mentors after a session
CREATE TABLE session_notes (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT UNSIGNED UNIQUE,
    mentor_id INT UNSIGNED NOT NULL,
    notes TEXT NOT NULL,
    follow_up_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (appointment_id) REFERENCES appointments(id) ON DELETE CASCADE,
    FOREIGN KEY (mentor_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 9. messages table - Private messages between students and mentors
CREATE TABLE messages (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    sender_id INT UNSIGNED NOT NULL,
    receiver_id INT UNSIGNED NOT NULL,
    message TEXT NOT NULL,
    is_read BOOLEAN DEFAULT FALSE,
    appointment_id INT UNSIGNED,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (sender_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (receiver_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (appointment_id) REFERENCES appointments(id) ON DELETE SET NULL,
    INDEX idx_sender_id (sender_id),
    INDEX idx_receiver_id (receiver_id),
    INDEX idx_is_read (is_read),
    INDEX idx_receiver_read (receiver_id, is_read),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 10. feedback table - Student feedback on completed sessions
CREATE TABLE feedback (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT UNSIGNED UNIQUE,
    student_id INT UNSIGNED NOT NULL,
    mentor_id INT UNSIGNED NOT NULL,
    rating TINYINT UNSIGNED NOT NULL,
    comments TEXT,
    is_anonymous BOOLEAN DEFAULT FALSE,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (appointment_id) REFERENCES appointments(id) ON DELETE CASCADE,
    FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (mentor_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT chk_rating CHECK (rating BETWEEN 1 AND 5)
) ENGINE=InnoDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 11. resources table - Library of articles, videos, and other materials
CREATE TABLE resources (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    type ENUM('article', 'video', 'link') NOT NULL,
    url VARCHAR(500) NOT NULL,
    description TEXT,
    uploaded_by INT UNSIGNED,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (uploaded_by) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_type (type),
    INDEX idx_uploaded_by (uploaded_by)
) ENGINE=InnoDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 12. mentor_student_assignments table - Tracks which mentors are assigned to which students
CREATE TABLE mentor_student_assignments (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    mentor_id INT UNSIGNED NOT NULL,
    student_id INT UNSIGNED NOT NULL,
    assigned_date DATE NOT NULL,
    is_primary BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (mentor_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY unique_mentor_student (mentor_id, student_id),
    INDEX idx_mentor_id (mentor_id),
    INDEX idx_student_id (student_id)
) ENGINE=InnoDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 13. notifications table - For in-app notifications
CREATE TABLE notifications (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,
    type VARCHAR(50) NOT NULL,
    message TEXT NOT NULL,
    is_read BOOLEAN DEFAULT FALSE,
    link VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_is_read (is_read),
    INDEX idx_user_read (user_id, is_read),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- ========================================
-- SAMPLE SEED DATA
-- ========================================

-- Insert specializations
INSERT INTO specializations (name) VALUES 
('Academic'),
('Career'),
('Psychological');

-- Insert admin user (password: admin123 - bcrypt hash)
INSERT INTO users (email, password_hash, role, first_name, last_name) VALUES 
('admin@mentoraid.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj6ukx.LFvOa', 'Admin', 'User');

-- Insert mentors
INSERT INTO users (email, password_hash, role, first_name, last_name, phone) VALUES 
('sarah.jenkins@mentoraid.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj6ukx.LFvOa', 'mentor', 'Sarah', 'Jenkins', '555-0101'),
('marcus.thompson@mentoraid.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj6ukx.LFvOa', 'mentor', 'Marcus', 'Thompson', '555-0102');

-- Get mentor IDs for profile insertion
SET @sarah_id = LAST_INSERT_ID();
SET @marcus_id = @sarah_id + 1;

-- Insert mentor profiles
INSERT INTO mentor_profiles (mentor_id, employee_id, qualifications, bio, years_experience) VALUES 
(@sarah_id, 'EMP001', 'PhD in Education, MSc Counseling', 'Dr. Sarah Jenkins has over 10 years of experience in academic counseling and student success strategies. Specializes in helping students overcome academic challenges and develop effective study habits.', 10),
(@marcus_id, 'EMP002', 'MBA, BA Psychology', 'Marcus Thompson is a former HR Director with 15 years of experience in career development and corporate recruitment. Passionate about helping students find their career path and achieve professional goals.', 15);

-- Assign specializations to mentors
INSERT INTO mentor_specializations (mentor_id, specialization_id) VALUES 
(@sarah_id, 1), -- Academic
(@sarah_id, 3), -- Psychological
(@marcus_id, 2); -- Career

-- Insert students
INSERT INTO users (email, password_hash, role, first_name, last_name, phone) VALUES 
('john.student@mentoraid.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj6ukx.LFvOa', 'student', 'John', 'Smith', '555-0201'),
('jane.student@mentoraid.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj6ukx.LFvOa', 'student', 'Jane', 'Doe', '555-0202');

-- Get student IDs for profile insertion
SET @john_id = LAST_INSERT_ID();
SET @jane_id = @john_id + 1;

-- Insert student profiles
INSERT INTO student_profiles (student_id, student_number, program, year_of_study, date_of_birth, gender) VALUES 
(@john_id, 'STU2024001', 'Computer Science', 2, '2003-05-15', 'M'),
(@jane_id, 'STU2024002', 'Business Administration', 3, '2002-08-22', 'F');

-- Insert availability slots for mentors
INSERT INTO availability (mentor_id, day_of_week, start_time, end_time) VALUES 
(@sarah_id, 1, '09:00:00', '12:00:00'), -- Monday
(@sarah_id, 1, '14:00:00', '17:00:00'), -- Monday
(@sarah_id, 3, '10:00:00', '13:00:00'), -- Wednesday
(@sarah_id, 5, '09:00:00', '12:00:00'), -- Friday
(@marcus_id, 2, '13:00:00', '17:00:00'), -- Tuesday
(@marcus_id, 4, '09:00:00', '12:00:00'), -- Thursday
(@marcus_id, 5, '14:00:00', '18:00:00'); -- Friday

-- Insert sample resources
INSERT INTO resources (title, type, url, description, uploaded_by) VALUES 
('Mastering Time Management', 'article', 'https://example.com/time-management', 'A comprehensive guide to balancing academics and personal life effectively.', @sarah_id),
('Interview Preparation Tips', 'video', 'https://example.com/interview-tips', 'Essential tips for acing job interviews and making a great first impression.', @marcus_id),
('Stress Management Techniques', 'link', 'https://example.com/stress-management', 'Quick exercises and strategies to reduce anxiety during exams and stressful periods.', @sarah_id);

-- Insert sample appointments
INSERT INTO appointments (student_id, mentor_id, appointment_date, start_time, end_time, status, notes) VALUES 
(@john_id, @sarah_id, '2024-12-20', '10:00:00', '11:00:00', 'confirmed', 'Need help with study strategies for final exams'),
(@jane_id, @marcus_id, '2024-12-21', '14:00:00', '15:00:00', 'pending', 'Career guidance for internship opportunities');

-- Insert sample mentor-student assignments
INSERT INTO mentor_student_assignments (mentor_id, student_id, assigned_date, is_primary) VALUES 
(@sarah_id, @john_id, '2024-09-01', TRUE),
(@marcus_id, @jane_id, '2024-09-01', TRUE);

-- Insert sample notifications
INSERT INTO notifications (user_id, type, message, link) VALUES 
(@john_id, 'appointment_reminder', 'You have an appointment with Dr. Sarah Jenkins tomorrow at 10:00 AM', '/appointments'),
(@jane_id, 'new_message', 'You have a new message from Marcus Thompson', '/messages');

-- ========================================
-- SCHEMA COMPLETION
-- ========================================

-- Display summary
SELECT 'Database schema created successfully with sample data!' AS message;
SELECT COUNT(*) AS total_users FROM users;
SELECT COUNT(*) AS total_mentors FROM users WHERE role = 'mentor';
SELECT COUNT(*) AS total_students FROM users WHERE role = 'student';
SELECT COUNT(*) AS total_appointments FROM appointments;
SELECT COUNT(*) AS total_resources FROM resources;
