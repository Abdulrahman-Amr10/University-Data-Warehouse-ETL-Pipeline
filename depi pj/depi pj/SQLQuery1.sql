-- =============================================================================
-- Project: Student Performance Data Warehouse (Star Schema Architecture)
-- Target Engine: Microsoft SQL Server (T-SQL)
-- File 1: DDL (Schema & Tables Creation)
-- =============================================================================

USE master;
GO

-- إنشاء قاعدة البيانات إن لم تكن موجودة
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'depi_05')
BEGIN
    CREATE DATABASE depi_05;
END
GO

USE depi_05;
GO

-- 1. إنشاء المخططات (Schemas)
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'university')
BEGIN
    EXEC('CREATE SCHEMA university');
END
GO

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'dw')
BEGIN
    EXEC('CREATE SCHEMA dw');
END
GO

-- 2. حذف جداول مستودع البيانات أولاً لتنظيف البيئة
DROP TABLE IF EXISTS dw.Fact_Finance_Transactions;
DROP TABLE IF EXISTS dw.Fact_Attendance;
DROP TABLE IF EXISTS dw.Fact_Grades;
DROP TABLE IF EXISTS dw.Dim_Date;
DROP TABLE IF EXISTS dw.Dim_Semesters;
DROP TABLE IF EXISTS dw.Dim_Courses;
DROP TABLE IF EXISTS dw.Dim_Staff_Instructors;
DROP TABLE IF EXISTS dw.Dim_Students;
DROP TABLE IF EXISTS dw.Dim_Departments;
GO

-- 3. حذف الجداول التشغيلية بالترتيب العكسي للاعتماديات
DROP TABLE IF EXISTS university.Facilities_Bookings;
DROP TABLE IF EXISTS university.Housing;
DROP TABLE IF EXISTS university.Payroll;
DROP TABLE IF EXISTS university.Department_Budget_Tracking;
DROP TABLE IF EXISTS university.Instructor_Contracts;
DROP TABLE IF EXISTS university.Staff;
DROP TABLE IF EXISTS university.Scholarships;
DROP TABLE IF EXISTS university.Tuition_Payments;
DROP TABLE IF EXISTS university.Grades;
DROP TABLE IF EXISTS university.Attendance;
DROP TABLE IF EXISTS university.Assessments;
DROP TABLE IF EXISTS university.Course_Prerequisites;
DROP TABLE IF EXISTS university.Courses;
DROP TABLE IF EXISTS university.Instructors;
DROP TABLE IF EXISTS university.Students;
DROP TABLE IF EXISTS university.Academic_Semesters;
DROP TABLE IF EXISTS university.Departments;
GO

-- =============================================================================
-- PART 1: OPERATIONAL TABLES (UNIVERSITY SCHEMA) - الجداول التشغيلية الأصلية
-- =============================================================================

-- 1. Departments
CREATE TABLE university.Departments (
    dept_id     INT             IDENTITY(1,1) PRIMARY KEY,
    dept_name   NVARCHAR(100)   NOT NULL UNIQUE,
    budget      DECIMAL(15, 2)  NOT NULL CONSTRAINT chk_dept_budget CHECK (budget >= 0)
);

-- 2. Academic_Semesters
CREATE TABLE university.Academic_Semesters (
    semester_id     VARCHAR(20)     PRIMARY KEY,
    academic_year   VARCHAR(10)     NOT NULL,
    term            VARCHAR(20)     NOT NULL CONSTRAINT chk_semester_term CHECK (term IN ('First', 'Second', 'Summer'))
);

-- 3. Students
CREATE TABLE university.Students (
    student_id      INT             IDENTITY(1,1) PRIMARY KEY,
    student_name    NVARCHAR(150)   NOT NULL,
    email           VARCHAR(150)    NOT NULL UNIQUE,
    gender          VARCHAR(20)     NOT NULL CONSTRAINT chk_student_gender CHECK (gender IN ('Male', 'Female', 'Other')),
    enrollment_year INT             NOT NULL CONSTRAINT chk_student_year CHECK (enrollment_year >= 1900),
    dept_id         INT             NOT NULL CONSTRAINT fk_student_dept FOREIGN KEY REFERENCES university.Departments(dept_id)
);

-- 4. Instructors
CREATE TABLE university.Instructors (
    instructor_id   INT             IDENTITY(1,1) PRIMARY KEY,
    instructor_name NVARCHAR(150)   NOT NULL,
    dept_id         INT             NOT NULL CONSTRAINT fk_instructor_dept FOREIGN KEY REFERENCES university.Departments(dept_id)
);

-- 5. Courses
CREATE TABLE university.Courses (
    course_id       INT             IDENTITY(1,1) PRIMARY KEY,
    course_name     NVARCHAR(200)   NOT NULL,
    credits         INT             NOT NULL CONSTRAINT chk_course_credits CHECK (credits BETWEEN 1 AND 6),
    instructor_id   INT             NOT NULL CONSTRAINT fk_course_instructor FOREIGN KEY REFERENCES university.Instructors(instructor_id)
);

-- 6. Course_Prerequisites
CREATE TABLE university.Course_Prerequisites (
    prereq_id               INT     IDENTITY(1,1) PRIMARY KEY,
    course_id               INT     NOT NULL CONSTRAINT fk_prereq_course FOREIGN KEY REFERENCES university.Courses(course_id),
    prerequisite_course_id  INT     NOT NULL CONSTRAINT fk_prereq_required FOREIGN KEY REFERENCES university.Courses(course_id),
    CONSTRAINT chk_no_self_prereq CHECK (course_id <> prerequisite_course_id),
    CONSTRAINT uq_course_prereq   UNIQUE (course_id, prerequisite_course_id)
);

-- 7. Assessments
CREATE TABLE university.Assessments (
    assessment_id   INT             IDENTITY(1,1) PRIMARY KEY,
    course_id       INT             NOT NULL CONSTRAINT fk_assessment_course FOREIGN KEY REFERENCES university.Courses(course_id),
    assessment_type VARCHAR(30)     NOT NULL CONSTRAINT chk_assessment_type CHECK (assessment_type IN ('Midterm', 'Final', 'Quiz', 'Project')),
    max_score       DECIMAL(6, 2)   NOT NULL CONSTRAINT chk_assessment_score CHECK (max_score > 0)
);

-- 8. Attendance
CREATE TABLE university.Attendance (
    attendance_id   INT             IDENTITY(1,1) PRIMARY KEY,
    student_id      INT             NOT NULL CONSTRAINT fk_attendance_student FOREIGN KEY REFERENCES university.Students(student_id),
    course_id       INT             NOT NULL CONSTRAINT fk_attendance_course FOREIGN KEY REFERENCES university.Courses(course_id),
    date            DATE            NOT NULL,
    status          VARCHAR(10)     NOT NULL CONSTRAINT chk_attendance_status CHECK (status IN ('Present', 'Absent')),
    CONSTRAINT uq_attendance UNIQUE (student_id, course_id, date)
);

-- 9. Grades
CREATE TABLE university.Grades (
    grade_id        INT             IDENTITY(1,1) PRIMARY KEY,
    student_id      INT             NOT NULL CONSTRAINT fk_grade_student FOREIGN KEY REFERENCES university.Students(student_id),
    assessment_id   INT             NOT NULL CONSTRAINT fk_grade_assessment FOREIGN KEY REFERENCES university.Assessments(assessment_id),
    semester_id     VARCHAR(20)     NOT NULL CONSTRAINT fk_grade_semester KEY REFERENCES university.Academic_Semesters(semester_id),
    grade_score     DECIMAL(6, 2)   NOT NULL CONSTRAINT chk_grade_score CHECK (grade_score >= 0),
    CONSTRAINT uq_grade UNIQUE (student_id, assessment_id, semester_id)
);

-- 10. Tuition_Payments
CREATE TABLE university.Tuition_Payments (
    payment_id      INT             IDENTITY(1,1) PRIMARY KEY,
    student_id      INT             NOT NULL CONSTRAINT fk_payment_student FOREIGN KEY REFERENCES university.Students(student_id),
    semester_id     VARCHAR(20)     NOT NULL CONSTRAINT fk_payment_semester FOREIGN KEY REFERENCES university.Academic_Semesters(semester_id),
    amount          DECIMAL(10, 2)  NOT NULL CONSTRAINT chk_payment_amount CHECK (amount > 0),
    due_date        DATE            NOT NULL,
    status          VARCHAR(10)     NOT NULL CONSTRAINT chk_payment_status CHECK (status IN ('Paid', 'Pending', 'Overdue'))
);

-- 11. Scholarships
CREATE TABLE university.Scholarships (
    scholarship_id      INT             IDENTITY(1,1) PRIMARY KEY,
    student_id          INT             NOT NULL CONSTRAINT fk_scholarship_student FOREIGN KEY REFERENCES university.Students(student_id),
    scholarship_type    VARCHAR(30)     NOT NULL CONSTRAINT chk_scholarship_type CHECK (scholarship_type IN ('Merit', 'Need-based', 'Athletic')),
    amount              DECIMAL(10, 2)  NOT NULL CONSTRAINT chk_scholarship_amount CHECK (amount > 0),
    awarded_date        DATE            NOT NULL
);

-- 12. Staff
CREATE TABLE university.Staff (
    staff_id    INT             IDENTITY(1,1) PRIMARY KEY,
    staff_name  NVARCHAR(150)   NOT NULL,
    dept_id     INT             NOT NULL CONSTRAINT fk_staff_dept FOREIGN KEY REFERENCES university.Departments(dept_id),
    role        VARCHAR(30)     NOT NULL CONSTRAINT chk_staff_role CHECK (role IN ('Admin', 'Security', 'IT', 'Maintenance')),
    hire_date   DATE            NOT NULL
);

-- 13. Instructor_Contracts
CREATE TABLE university.Instructor_Contracts (
    contract_id     INT             IDENTITY(1,1) PRIMARY KEY,
    instructor_id   INT             NOT NULL CONSTRAINT fk_contract_instructor FOREIGN KEY REFERENCES university.Instructors(instructor_id),
    salary          DECIMAL(10, 2)  NOT NULL CONSTRAINT chk_contract_salary CHECK (salary > 0),
    contract_type   VARCHAR(20)     NOT NULL CONSTRAINT chk_contract_type CHECK (contract_type IN ('Full-time', 'Part-time', 'Visiting')),
    start_date      DATE            NOT NULL,
    end_date        DATE,
    CONSTRAINT chk_contract_dates CHECK (end_date IS NULL OR end_date > start_date)
);

-- 14. Department_Budget_Tracking
CREATE TABLE university.Department_Budget_Tracking (
    budget_record_id    INT             IDENTITY(1,1) PRIMARY KEY,
    dept_id             INT             NOT NULL CONSTRAINT fk_budget_dept FOREIGN KEY REFERENCES university.Departments(dept_id),
    semester_id         VARCHAR(20)     NOT NULL CONSTRAINT fk_budget_semester FOREIGN KEY REFERENCES university.Academic_Semesters(semester_id),
    allocated_budget    DECIMAL(15, 2)  NOT NULL CONSTRAINT chk_allocated_budget CHECK (allocated_budget >= 0),
    spent_amount        DECIMAL(15, 2)  NOT NULL CONSTRAINT chk_spent_amount CHECK (spent_amount >= 0),
    CONSTRAINT uq_dept_semester_budget UNIQUE (dept_id, semester_id)
);

-- 15. Payroll
CREATE TABLE university.Payroll (
    payroll_id      INT             IDENTITY(1,1) PRIMARY KEY,
    staff_id        INT             NULL CONSTRAINT fk_payroll_staff FOREIGN KEY REFERENCES university.Staff(staff_id),
    instructor_id   INT             NULL CONSTRAINT fk_payroll_instructor FOREIGN KEY REFERENCES university.Instructors(instructor_id),
    employee_type   VARCHAR(15)     NOT NULL CONSTRAINT chk_payroll_type CHECK (employee_type IN ('Staff', 'Instructor')),
    payment_month   DATE            NOT NULL,
    amount_paid     DECIMAL(10, 2)  NOT NULL CONSTRAINT chk_payroll_amount CHECK (amount_paid > 0),
    CONSTRAINT chk_payroll_owner CHECK (
        (employee_type = 'Staff' AND staff_id IS NOT NULL AND instructor_id IS NULL) OR
        (employee_type = 'Instructor' AND instructor_id IS NOT NULL AND staff_id IS NULL)
    )
);

-- 16. Housing
CREATE TABLE university.Housing (
    housing_id      INT             IDENTITY(1,1) PRIMARY KEY,
    student_id      INT             NOT NULL CONSTRAINT fk_housing_student FOREIGN KEY REFERENCES university.Students(student_id),
    room_number     VARCHAR(20)     NOT NULL,
    room_type       VARCHAR(15)     NOT NULL CONSTRAINT chk_housing_type CHECK (room_type IN ('Single', 'Double', 'Suite')),
    fee             DECIMAL(10, 2)  NOT NULL CONSTRAINT chk_housing_fee CHECK (fee > 0),
    semester_id     VARCHAR(20)     NOT NULL CONSTRAINT fk_housing_semester FOREIGN KEY REFERENCES university.Academic_Semesters(semester_id),
    CONSTRAINT uq_housing UNIQUE (student_id, semester_id)
);

-- 17. Facilities_Bookings
CREATE TABLE university.Facilities_Bookings (
    booking_id      INT             IDENTITY(1,1) PRIMARY KEY,
    facility_name   NVARCHAR(200)   NOT NULL,
    booked_by_type  VARCHAR(20)     NOT NULL CONSTRAINT chk_booking_type CHECK (booked_by_type IN ('Department', 'Instructor')),
    dept_id         INT             NULL CONSTRAINT fk_booking_dept FOREIGN KEY REFERENCES university.Departments(dept_id),
    instructor_id   INT             NULL CONSTRAINT fk_booking_instructor FOREIGN KEY REFERENCES university.Instructors(instructor_id),
    booking_date    DATE            NOT NULL,
    start_time      TIME            NOT NULL,
    end_time        TIME            NOT NULL,
    CONSTRAINT chk_booking_times CHECK (end_time > start_time),
    CONSTRAINT chk_booking_owner CHECK (
        (booked_by_type = 'Department' AND dept_id IS NOT NULL AND instructor_id IS NULL) OR
        (booked_by_type = 'Instructor' AND instructor_id IS NOT NULL AND dept_id IS NULL)
    )
);
GO

-- =============================================================================
-- PART 2: DATA WAREHOUSE TABLES (DW SCHEMA) - جداول مستودع البيانات
-- =============================================================================

-- 1. Dim_Departments
CREATE TABLE dw.Dim_Departments (
    Dim_Dept_Key    INT IDENTITY(1,1) PRIMARY KEY,
    dept_id         INT NOT NULL,
    dept_name       NVARCHAR(100) NOT NULL,
    budget          DECIMAL(15, 2) NOT NULL
);

-- 2. Dim_Students (مع ميزة الـ Denormalization لإلغاء الـ Join المعقد)
CREATE TABLE dw.Dim_Students (
    Dim_Student_Key INT IDENTITY(1,1) PRIMARY KEY,
    student_id      INT NOT NULL,
    student_name    NVARCHAR(150) NOT NULL,
    email           VARCHAR(150) NOT NULL,
    gender          VARCHAR(20) NOT NULL,
    enrollment_year INT NOT NULL,
    dept_name       NVARCHAR(100) NOT NULL
);

-- 3. Dim_Staff_Instructors (دمج طاقم العمل بالكامل لتسهيل تحليل المصاريف الإدارية)
CREATE TABLE dw.Dim_Staff_Instructors (
    Dim_Employee_Key INT IDENTITY(1,1) PRIMARY KEY,
    employee_id      INT NOT NULL, 
    employee_name    NVARCHAR(150) NOT NULL,
    employee_type    VARCHAR(15) NOT NULL, 
    role_or_type     VARCHAR(30) NOT NULL, 
    dept_name        NVARCHAR(100) NOT NULL
);

-- 4. Dim_Courses
CREATE TABLE dw.Dim_Courses (
    Dim_Course_Key   INT IDENTITY(1,1) PRIMARY KEY,
    course_id        INT NOT NULL,
    course_name      NVARCHAR(200) NOT NULL,
    credits          INT NOT NULL,
    instructor_name  NVARCHAR(150) NOT NULL 
);

-- 5. Dim_Semesters
CREATE TABLE dw.Dim_Semesters (
    Dim_Semester_Key INT IDENTITY(1,1) PRIMARY KEY,
    semester_id      VARCHAR(20) NOT NULL,
    academic_year    VARCHAR(10) NOT NULL,
    term             VARCHAR(20) NOT NULL
);

-- 6. Dim_Date (جدول أبعاد الوقت)
CREATE TABLE dw.Dim_Date (
    Date_Key         INT PRIMARY KEY, 
    Full_Date        DATE NOT NULL,
    Day_Of_Month     INT NOT NULL,
    Month_Number     INT NOT NULL,
    Month_Name       VARCHAR(15) NOT NULL,
    Quarter          INT NOT NULL,
    Year             INT NOT NULL
);

-- 7. Fact_Grades (جدول حقائق درجات الطلاب)
CREATE TABLE dw.Fact_Grades (
    Fact_Grade_ID    INT IDENTITY(1,1) PRIMARY KEY,
    Dim_Student_Key  INT NOT NULL CONSTRAINT fk_dw_grade_student FOREIGN KEY REFERENCES dw.Dim_Students(Dim_Student_Key),
    Dim_Course_Key   INT NOT NULL CONSTRAINT fk_dw_grade_course FOREIGN KEY REFERENCES dw.Dim_Courses(Dim_Course_Key),
    Dim_Semester_Key INT NOT NULL CONSTRAINT fk_dw_grade_semester FOREIGN KEY REFERENCES dw.Dim_Semesters(Dim_Semester_Key),
    assessment_type  VARCHAR(30) NOT NULL, 
    grade_score      DECIMAL(6, 2) NOT NULL,
    max_score        DECIMAL(6, 2) NOT NULL,
    is_passed        BIT NOT NULL 
);

-- 8. Fact_Attendance (جدول حقائق حضور وغياب الطلاب)
CREATE TABLE dw.Fact_Attendance (
    Fact_Attendance_ID INT IDENTITY(1,1) PRIMARY KEY,
    Dim_Student_Key    INT NOT NULL CONSTRAINT fk_dw_attendance_student FOREIGN KEY REFERENCES dw.Dim_Students(Dim_Student_Key),
    Dim_Course_Key     INT NOT NULL CONSTRAINT fk_dw_attendance_course FOREIGN KEY REFERENCES dw.Dim_Courses(Dim_Course_Key),
    Date_Key           INT NOT NULL CONSTRAINT fk_dw_attendance_date FOREIGN KEY REFERENCES dw.Dim_Date(Date_Key),
    status             VARCHAR(10) NOT NULL 
);

-- 9. Fact_Finance_Transactions (حركات الميزانيات والرواتب والمصاريف)
CREATE TABLE dw.Fact_Finance_Transactions (
    Fact_Finance_ID  INT IDENTITY(1,1) PRIMARY KEY,
    Dim_Dept_Key     INT NULL CONSTRAINT fk_dw_finance_dept FOREIGN KEY REFERENCES dw.Dim_Departments(Dim_Dept_Key),
    Dim_Student_Key  INT NULL CONSTRAINT fk_dw_finance_student FOREIGN KEY REFERENCES dw.Dim_Students(Dim_Student_Key),
    Dim_Employee_Key INT NULL CONSTRAINT fk_dw_finance_employee FOREIGN KEY REFERENCES dw.Dim_Staff_Instructors(Dim_Employee_Key),
    Dim_Semester_Key INT NULL CONSTRAINT fk_dw_finance_semester FOREIGN KEY REFERENCES dw.Dim_Semesters(Dim_Semester_Key),
    Transaction_Type VARCHAR(50) NOT NULL, 
    Amount           DECIMAL(15, 2) NOT NULL,
    Date_Key         INT NULL CONSTRAINT fk_dw_finance_date FOREIGN KEY REFERENCES dw.Dim_Date(Date_Key)
);
GO

-- =============================================================================
-- PART 3: INDEXES FOR PERFORMANCE OPTIMIZATION - الفهارس لرفع سرعة الاستعلامات
-- =============================================================================

-- فهارس الجداول التشغيلية الأصلية
CREATE INDEX idx_students_dept          ON university.Students(dept_id);
CREATE INDEX idx_instructors_dept       ON university.Instructors(dept_id);
CREATE INDEX idx_courses_instructor     ON university.Courses(instructor_id);
CREATE INDEX idx_grades_student         ON university.Grades(student_id);
CREATE INDEX idx_attendance_student     ON university.Attendance(student_id, course_id);
CREATE INDEX idx_payments_student       ON university.Tuition_Payments(student_id, status);
CREATE INDEX idx_payroll_search         ON university.Payroll(payment_month, employee_type);

-- فهارس مستودع البيانات (Data Warehouse Indexes) لتسريع الفلاتر ولوحات التحكم
CREATE INDEX idx_dw_fact_grades_perf    ON dw.Fact_Grades(Dim_Student_Key, Dim_Course_Key);
CREATE INDEX idx_dw_fact_attend_perf    ON dw.Fact_Attendance(Dim_Student_Key, Date_Key);
CREATE INDEX idx_dw_finance_type        ON dw.Fact_Finance_Transactions(Transaction_Type);
GO