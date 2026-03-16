# MentorAid Database Setup Guide

## Overview

This document provides instructions for setting up the MentorAid MySQL database with the complete schema including all tables, relationships, and sample data.

## Quick Setup

### Prerequisites
- MySQL 8.0+ installed
- MySQL command line tools
- Administrative privileges

### Installation Steps

1. **Execute the schema script:**
   ```bash
   mysql -u root -p < mentoraid_schema.sql
   ```

2. **Verify installation:**
   ```sql
   USE mentoraid;
   SHOW TABLES;
   ```

## Database Structure

### Core Tables

#### 1. users
- **Purpose**: Central user table for authentication and profiles
- **Key Fields**: id, email, password_hash, role, first_name, last_name
- **Roles**: student, mentor, admin
- **Security**: Bcrypt password hashing

#### 2. student_profiles
- **Purpose**: Extended information for students
- **Key Fields**: student_number, program, year_of_study, date_of_birth
- **Relationship**: One-to-one with users table

#### 3. mentor_profiles
- **Purpose**: Extended information for mentors/counsellors
- **Key Fields**: employee_id, qualifications, bio, years_experience
- **Relationship**: One-to-one with users table

#### 4. specializations
- **Purpose**: Lookup table for mentor areas of expertise
- **Values**: Academic, Career, Psychological

#### 5. mentor_specializations
- **Purpose**: Many-to-many relationship between mentors and specializations
- **Key Fields**: mentor_id, specialization_id

#### 6. availability
- **Purpose**: Mentor weekly availability schedule
- **Key Fields**: mentor_id, day_of_week, start_time, end_time
- **Days**: 0=Monday through 6=Sunday

#### 7. appointments
- **Purpose**: Session bookings between students and mentors
- **Key Fields**: student_id, mentor_id, appointment_date, start_time, end_time, status
- **Status**: pending, confirmed, completed, cancelled

#### 8. session_notes
- **Purpose**: Private mentor notes after sessions
- **Key Fields**: appointment_id, mentor_id, notes, follow_up_date

#### 9. messages
- **Purpose**: Private messaging between users
- **Key Fields**: sender_id, receiver_id, message, is_read, appointment_id

#### 10. feedback
- **Purpose**: Student feedback on completed sessions
- **Key Fields**: appointment_id, student_id, mentor_id, rating, comments
- **Rating**: 1-5 stars with validation

#### 11. resources
- **Purpose**: Library of educational materials
- **Key Fields**: title, type, url, description, uploaded_by
- **Types**: article, video, link

#### 12. mentor_student_assignments
- **Purpose**: Tracks mentor-student relationships
- **Key Fields**: mentor_id, student_id, assigned_date, is_primary

#### 13. notifications
- **Purpose**: In-app notifications
- **Key Fields**: user_id, type, message, is_read, link

## Sample Data

The schema includes comprehensive sample data:

### Users
- **Admin**: admin@mentoraid.com (password: admin123)
- **Mentors**: 2 mentors with profiles and specializations
- **Students**: 2 students with academic profiles

### Specializations
- Academic
- Career  
- Psychological

### Appointments
- Sample appointments for testing booking system

### Resources
- 3 sample resources (articles, videos, links)

### Other Data
- Availability slots
- Mentor-student assignments
- Notifications

## Security Features

### Password Security
- All passwords use bcrypt hashing
- Minimum password length enforced at application level

### Data Integrity
- Foreign key constraints with CASCADE deletes
- ENUM types for validated input
- CHECK constraints for rating validation

### Access Control
- Role-based permissions handled at application level
- Soft deletes via is_active flags

## Performance Optimizations

### Indexes
- Primary keys on all tables
- Foreign key indexes for join performance
- Composite indexes on frequently queried columns
- Search optimization indexes

### Query Performance
- Optimized for common queries:
  - User authentication by email
  - Mentor availability by day/time
  - Appointment lists by user
  - Message threads between users

## Character Encoding

- **Character Set**: utf8mb4
- **Collation**: utf8mb4_unicode_ci
- **Benefits**: Full Unicode support, emoji compatibility

## Backup and Maintenance

### Recommended Backup Strategy
```bash
# Full backup
mysqldump -u root -p mentoraid > mentoraid_backup.sql

# Schema only
mysqldump -u root -p --no-data mentoraid > mentoraid_schema.sql

# Data only  
mysqldump -u root -p --no-create-info mentoraid > mentoraid_data.sql
```

### Maintenance Tasks
- Regular backups
- Index optimization
- Log rotation
- Performance monitoring

## Connection Examples

### Node.js (mysql2)
```javascript
const mysql = require('mysql2');
const connection = mysql.createConnection({
  host: 'localhost',
  user: 'root',
  password: 'your_password',
  database: 'mentoraid',
  charset: 'utf8mb4'
});
```

### Python (mysql-connector)
```python
import mysql.connector
conn = mysql.connector.connect(
    host='localhost',
    user='root',
    password='your_password',
    database='mentoraid',
    charset='utf8mb4'
)
```

## Troubleshooting

### Common Issues

1. **Character Encoding Issues**
   - Ensure utf8mb4 is used throughout
   - Check connection charset settings

2. **Foreign Key Constraints**
   - Verify data insertion order
   - Check for orphaned records

3. **Performance Issues**
   - Review query execution plans
   - Check index usage
   - Monitor slow query log

### Verification Queries

```sql
-- Check table structure
DESCRIBE users;

-- Verify relationships
SELECT 
    TABLE_NAME,
    COLUMN_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE 
WHERE REFERENCED_TABLE_SCHEMA = 'mentoraid';

-- Check indexes
SHOW INDEX FROM appointments;

-- Verify sample data
SELECT COUNT(*) FROM users GROUP BY role;
```

## Next Steps

1. **Application Integration**: Update your application to connect to the new database
2. **API Development**: Create REST endpoints for database operations
3. **Authentication**: Implement login/registration with bcrypt
4. **Testing**: Use sample data for development and testing
5. **Migration**: Plan data migration from existing systems if needed

## Support

For database-related issues:
1. Check MySQL error logs
2. Verify connection parameters
3. Test with simple queries first
4. Review foreign key constraints
5. Monitor performance metrics
