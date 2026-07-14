-- =============================================================================
-- Project: University ERP Data Engineering
-- Target Engine: Microsoft SQL Server (T-SQL)
-- File 2: DML (Sample Data Insertion)
-- =============================================================================

USE depi_05;
GO

INSERT INTO university.Departments (dept_name, budget) VALUES
    ('Computer Science',        850000.00),
    ('Information Systems',     720000.00),
    ('Mathematics',             600000.00),
    ('Business Administration', 950000.00),
    ('Electrical Engineering',  780000.00);

INSERT INTO university.Academic_Semesters (semester_id, academic_year, term) VALUES
    ('Fall2024',   '2024-2025', 'First'),
    ('Spring2025', '2024-2025', 'Second'),
    ('Summer2025', '2024-2025', 'Summer'),
    ('Fall2025',   '2025-2026', 'First');

INSERT INTO university.Students (student_name, email, gender, enrollment_year, dept_id) VALUES
    ('Ahmed Al-Rashid',     'ahmed.rashid@uni.edu',     'Male',   2022, 1),
    ('Sara Hassan',         'sara.hassan@uni.edu',      'Female', 2023, 1),
    ('Mohamed Youssef',     'm.youssef@uni.edu',        'Male',   2021, 2),
    ('Layla Ibrahim',       'layla.ibrahim@uni.edu',    'Female', 2022, 2),
    ('Omar Khalid',         'omar.khalid@uni.edu',      'Male',   2023, 3),
    ('Nour Samir',          'nour.samir@uni.edu',       'Female', 2021, 3),
    ('Youssef Adel',        'youssef.adel@uni.edu',     'Male',   2022, 4),
    ('Hana Mostafa',        'hana.mostafa@uni.edu',     'Female', 2023, 4),
    ('Karim Nasser',        'karim.nasser@uni.edu',     'Male',   2021, 5),
    ('Rania Fouad',         'rania.fouad@uni.edu',      'Female', 2022, 5);

INSERT INTO university.Instructors (instructor_name, dept_id) VALUES
    ('Dr. Khaled Mostafa',  1),
    ('Dr. Mervat Saad',     1),
    ('Dr. Tarek Nour',      2),
    ('Dr. Heba Samy',       2),
    ('Dr. Walid Fathy',     3),
    ('Dr. Iman Refaat',     4),
    ('Dr. Bassem Lotfy',    4),
    ('Dr. Noha Adly',       5);

INSERT INTO university.Courses (course_name, credits, instructor_id) VALUES
    ('Introduction to Programming',    3, 1),
    ('Data Structures & Algorithms',   3, 1),
    ('Database Systems',               3, 2),
    ('Information Systems Analysis',   3, 3),
    ('Data Warehousing',               3, 3),
    ('Linear Algebra',                 3, 5),
    ('Statistics for Data Science',    3, 5),
    ('Business Intelligence',          3, 6);

INSERT INTO university.Course_Prerequisites (course_id, prerequisite_course_id) VALUES
    (2, 1),   
    (3, 1),   
    (5, 3),   
    (8, 3),   
    (7, 6);   

INSERT INTO university.Assessments (course_id, assessment_type, max_score) VALUES
    (1, 'Midterm', 40), (1, 'Final', 60), (1, 'Quiz',    20),
    (2, 'Midterm', 40), (2, 'Final', 60), (2, 'Project', 30),
    (3, 'Midterm', 40), (3, 'Final', 60), (3, 'Quiz',    20),
    (4, 'Midterm', 40), (4, 'Final', 60), (4, 'Project', 30);

INSERT INTO university.Attendance (student_id, course_id, date, status) VALUES
    (1, 1, '2025-02-01', 'Present'), (1, 1, '2025-02-03', 'Present'),
    (1, 1, '2025-02-05', 'Absent'),  (1, 1, '2025-02-08', 'Present'),
    (2, 1, '2025-02-01', 'Absent'),  (2, 1, '2025-02-03', 'Absent'),
    (2, 1, '2025-02-05', 'Present'), (2, 1, '2025-02-08', 'Present');

INSERT INTO university.Grades (student_id, assessment_id, semester_id, grade_score) VALUES
    (1, 1,  'Spring2025', 35.0), (1, 2,  'Spring2025', 52.0),
    (1, 4,  'Spring2025', 38.0), (1, 5,  'Spring2025', 55.0),
    (2, 1,  'Spring2025', 28.0), (2, 2,  'Spring2025', 40.0);

INSERT INTO university.Tuition_Payments (student_id, semester_id, amount, due_date, status) VALUES
    (1,  'Spring2025', 5000.00, '2025-01-15', 'Paid'),
    (2,  'Spring2025', 5000.00, '2025-01-15', 'Paid'),
    (3,  'Spring2025', 5000.00, '2025-01-15', 'Pending'),
    (4,  'Spring2025', 5000.00, '2025-01-15', 'Overdue');

INSERT INTO university.Scholarships (student_id, scholarship_type, amount, awarded_date) VALUES
    (1,  'Merit',      3000.00, '2024-09-01'),
    (5,  'Merit',      3000.00, '2024-09-01'),
    (3,  'Need-based', 2500.00, '2024-09-01');

INSERT INTO university.Staff (staff_name, dept_id, role, hire_date) VALUES
    ('Mahmoud Sabry',   1, 'IT',          '2019-06-01'),
    ('Amira Lotfy',     2, 'Admin',       '2018-03-15'),
    ('Wael Shalaby',    3, 'Security',    '2020-01-10'),
    ('Doaa Ragab',      4, 'Admin',       '2017-09-01');

INSERT INTO university.Instructor_Contracts (instructor_id, salary, contract_type, start_date, end_date) VALUES
    (1, 12000.00, 'Full-time',  '2019-09-01', NULL),
    (2, 11000.00, 'Full-time',  '2020-09-01', NULL),
    (3, 10500.00, 'Full-time',  '2021-02-01', NULL),
    (4,  9000.00, 'Part-time',  '2022-09-01', '2026-08-31');

INSERT INTO university.Department_Budget_Tracking (dept_id, semester_id, allocated_budget, spent_amount) VALUES
    (1, 'Fall2024',   200000.00, 185000.00),
    (1, 'Spring2025', 210000.00, 198000.00),
    (2, 'Fall2024',   175000.00, 160000.00);

-- إدخال الرواتب المتوافقة مع المفاتيح الأجنبية الجديدة
INSERT INTO university.Payroll (instructor_id, staff_id, employee_type, payment_month, amount_paid) VALUES
    (1, NULL, 'Instructor', '2025-01-01', 12000.00),
    (2, NULL, 'Instructor', '2025-01-01', 11000.00),
    (NULL, 1, 'Staff',      '2025-01-01', 5500.00),
    (NULL, 2, 'Staff',      '2025-01-01', 5200.00);

INSERT INTO university.Housing (student_id, room_number, room_type, fee, semester_id) VALUES
    (1,  'A-101', 'Single', 2000.00, 'Spring2025'),
    (2,  'A-102', 'Double', 1500.00, 'Spring2025'),
    (3,  'B-201', 'Double', 1500.00, 'Spring2025');

INSERT INTO university.Facilities_Bookings (facility_name, booked_by_type, instructor_id, dept_id, booking_date, start_time, end_time) VALUES
    ('Lab A-01',         'Instructor', 1,    NULL, '2025-02-10', '09:00', '11:00'),
    ('Lecture Hall B-2', 'Department', NULL, 1,    '2025-02-11', '10:00', '12:00'),
    ('Lab A-02',         'Instructor', 3,    NULL, '2025-02-13', '08:00', '10:00');
GO