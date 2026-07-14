import pandas as pd
from faker import Faker
import random
from datetime import datetime, timedelta

fake = Faker()
random.seed(42)

# 1. Departments
depts = ['Computer Science', 'Information Systems', 'Engineering', 'Business', 'Basic Sciences']
df_departments = pd.DataFrame({
    'dept_id': range(1, 6),
    'dept_name': depts,
    'budget': [500000.00, 450000.00, 800000.00, 350000.00, 200000.00]
})

# 2. Academic Semesters
semesters = ['2025-Fall', '2026-Spring', '2026-Summer']
df_semesters = pd.DataFrame({
    'semester_id': semesters,
    'academic_year': ['2025-2026', '2025-2026', '2025-2026'],
    'term': ['First', 'Second', 'Summer']
})

# 3. Students
students_data = []
for i in range(1, 151): # 150 طالب
    students_data.append({
        'student_id': i,
        'student_name': fake.name(),
        'email': f"student_{i}@eui.edu.eg",
        'gender': random.choice(['Male', 'Female']),
        'enrollment_year': random.randint(2023, 2025),
        'dept_id': random.randint(1, 5)
    })
df_students = pd.DataFrame(students_data)

# 4. Instructors
instructors_data = []
for i in range(1, 21): # 20 دكتور ومحاضر
    instructors_data.append({
        'instructor_id': i,
        'instructor_name': f"Dr. {fake.name()}",
        'dept_id': random.randint(1, 5)
    })
df_instructors = pd.DataFrame(instructors_data)

# 5. Courses
courses_list = [
    ('Introduction to CS', 3), ('Database Systems', 4), ('Data Engineering', 3),
    ('Software Engineering', 3), ('Calculus I', 3), ('Discrete Math', 3),
    ('Machine Learning', 4), ('Business Management', 3), ('Data Warehouses', 3),
    ('Network Security', 3)
]
courses_data = []
for i, (name, credits) in enumerate(courses_list, 1):
    courses_data.append({
        'course_id': i,
        'course_name': name,
        'credits': credits,
        'instructor_id': random.randint(1, 20)
    })
df_courses = pd.DataFrame(courses_data)

# 6. Course Prerequisites
df_prereqs = pd.DataFrame({
    'prereq_id': [1, 2],
    'course_id': [2, 7], # Database & Machine Learning
    'prerequisite_course_id': [1, 5] # Calculus & Intro to CS
})

# 7. Assessments
assessments_data = []
idx = 1
for c_id in df_courses['course_id']:
    for a_type, max_s in [('Midterm', 20), ('Final', 40), ('Quiz', 10), ('Project', 30)]:
        assessments_data.append({
            'assessment_id': idx,
            'course_id': c_id,
            'assessment_type': a_type,
            'max_score': max_s
        })
        idx += 1
df_assessments = pd.DataFrame(assessments_data)

# 8. Attendance
attendance_data = []
idx = 1
start_date = datetime(2026, 2, 1)
for s_id in range(1, 51): # عينة من 50 طالب لتوفير المساحة والسرعة
    for c_id in random.sample(list(df_courses['course_id']), 3): # كل طالب مسجل 3 مواد
        for day in range(10): # 10 أيام حضور غياب
            current_date = start_date + timedelta(days=day)
            attendance_data.append({
                'attendance_id': idx,
                'student_id': s_id,
                'course_id': c_id,
                'date': current_date.strftime('%Y-%m-%d'),
                'status': random.choice(['Present', 'Present', 'Present', 'Absent']) # نسبة غياب 25% للتجربة
            })
            idx += 1
df_attendance = pd.DataFrame(attendance_data)

# 9. Grades
grades_data = []
idx = 1
for s_id in df_students['student_id']:
    # نفترض أن كل طالب يأخذ تقييمات مادتين عشوائيتين
    sampled_courses = random.sample(list(df_courses['course_id']), 2)
    relevant_assessments = df_assessments[df_assessments['course_id'].isin(sampled_courses)]
    for _, ass in relevant_assessments.iterrows():
        max_s = float(ass['max_score'])
        grades_data.append({
            'grade_id': idx,
            'student_id': s_id,
            'assessment_id': ass['assessment_id'],
            'semester_id': random.choice(semesters),
            'grade_score': round(random.uniform(max_s * 0.4, max_s), 2) # الدرجات تتراوح بين الـ 40% والـ 100%
        })
        idx += 1
df_grades = pd.DataFrame(grades_data)

# 10. Tuition Payments
payments_data = []
for i in df_students['student_id']:
    payments_data.append({
        'payment_id': i,
        'student_id': i,
        'semester_id': '2026-Spring',
        'amount': 25000.00,
        'due_date': '2026-02-15',
        'status': random.choice(['Paid', 'Paid', 'Pending', 'Overdue'])
    })
df_tuition = pd.DataFrame(payments_data)

# 11. Scholarships
scholarships_data = []
for i in range(1, 21):
    scholarships_data.append({
        'scholarship_id': i,
        'student_id': random.randint(1, 150),
        'scholarship_type': random.choice(['Merit', 'Need-based', 'Athletic']),
        'amount': random.choice([5000.00, 10000.00, 15000.00]),
        'awarded_date': '2025-09-01'
    })
df_scholarships = pd.DataFrame(scholarships_data)

# 12. Staff
roles = ['Admin', 'Security', 'IT', 'Maintenance']
staff_data = []
for i in range(1, 16): # 15 موظف
    staff_data.append({
        'staff_id': i,
        'staff_name': fake.name(),
        'dept_id': random.randint(1, 5),
        'role': random.choice(roles),
        'hire_date': '2022-05-01'
    })
df_staff = pd.DataFrame(staff_data)

# 13. Instructor Contracts
contracts_data = []
for i in df_instructors['instructor_id']:
    contracts_data.append({
        'contract_id': i,
        'instructor_id': i,
        'salary': random.choice([12000.00, 15000.00, 20000.00]),
        'contract_type': random.choice(['Full-time', 'Part-time']),
        'start_date': '2023-09-01',
        'end_date': None
    })
df_contracts = pd.DataFrame(contracts_data)

# 14. Budget Tracking
budget_track = []
idx = 1
for d_id in df_departments['dept_id']:
    for sem in semesters:
        budget_track.append({
            'budget_record_id': idx,
            'dept_id': d_id,
            'semester_id': sem,
            'allocated_budget': 150000.00,
            'spent_amount': random.uniform(80000.00, 140000.00)
        })
        idx += 1
df_budget_track = pd.DataFrame(budget_track)

# 15. Payroll
payroll_data = []
idx = 1
for i in df_staff['staff_id']:
    payroll_data.append({
        'payroll_id': idx, 'staff_id': i, 'instructor_id': None, 'employee_type': 'Staff',
        'payment_month': '2026-05-01', 'amount_paid': 6000.00
    })
    idx += 1
for i in df_instructors['instructor_id']:
    payroll_data.append({
        'payroll_id': idx, 'staff_id': None, 'instructor_id': i, 'employee_type': 'Instructor',
        'payment_month': '2026-05-01', 'amount_paid': 15000.00
    })
    idx += 1
df_payroll = pd.DataFrame(payroll_data)

# 16. Housing
housing_data = []
for i in range(1, 31):
    housing_data.append({
        'housing_id': i,
        'student_id': random.randint(1, 150),
        'room_number': f"Room-{random.randint(101, 305)}",
        'room_type': random.choice(['Single', 'Double', 'Suite']),
        'fee': 4000.00,
        'semester_id': '2026-Spring'
    })
df_housing = pd.DataFrame(housing_data)

# 17. Facilities Bookings
bookings_data = []
for i in range(1, 16):
    bookings_data.append({
        'booking_id': i,
        'facility_name': random.choice(['Main Lab', 'Conference Room A', 'Auditorium']),
        'booked_by_type': 'Department',
        'dept_id': random.randint(1, 5),
        'instructor_id': None,
        'booking_date': '2026-04-12',
        'start_time': '10:00:00',
        'end_time': '12:00:00'
    })
df_bookings = pd.DataFrame(bookings_data)

# حفظ جميع الملفات الـ 17 في المجلد المحدد مباشرة (Desktop)
path = "C:/Users/Fouad/Desktop/depi pj/"
df_departments.to_csv(f'{path}departments.csv', index=False)
df_semesters.to_csv(f'{path}academic_semesters.csv', index=False)
df_students.to_csv(f'{path}students.csv', index=False)
df_instructors.to_csv(f'{path}instructors.csv', index=False)
df_courses.to_csv(f'{path}courses.csv', index=False)
df_prereqs.to_csv(f'{path}course_prerequisites.csv', index=False)
df_assessments.to_csv(f'{path}assessments.csv', index=False)
df_attendance.to_csv(f'{path}attendance.csv', index=False)
df_grades.to_csv(f'{path}grades.csv', index=False)
df_tuition.to_csv(f'{path}tuition_payments.csv', index=False)
df_scholarships.to_csv(f'{path}scholarships.csv', index=False)
df_staff.to_csv(f'{path}staff.csv', index=False)
df_contracts.to_csv(f'{path}instructor_contracts.csv', index=False)
df_budget_track.to_csv(f'{path}department_budget_tracking.csv', index=False)
df_payroll.to_csv(f'{path}payroll.csv', index=False)
df_housing.to_csv(f'{path}housing.csv', index=False)
df_bookings.to_csv(f'{path}facilities_bookings.csv', index=False)

print("تمت عملية توليد كافة ملفات الـ CSV لجميع الجداول بنجاح داخل مجلد المشروع!")