import joblib
import pandas as pd

# تحميل النماذج
clf = joblib.load("models/pass_fail.pkl")
reg = joblib.load("models/gpa.pkl")

# بيانات الطالب
student = pd.DataFrame([{
    "Attendance": 90,
    "Assignment1": 95,
    "Assignment2": 88,
    "Quiz1": 19,
    "Quiz2": 18,
    "Midterm": 42,
    "Final": 85,
    "Previous_GPA": 3.0
}])

# التوقع
status = clf.predict(student)[0]
gpa = reg.predict(student)[0]

# عرض النتيجة
print("=" * 40)
print(f"Prediction : {status}")
print(f"Expected GPA : {gpa:.2f}")
print("=" * 40)

# الأسباب
print("\nReasons:")

attendance = student["Attendance"].iloc[0]
midterm = student["Midterm"].iloc[0]
assignment_avg = (
    student["Assignment1"].iloc[0] +
    student["Assignment2"].iloc[0]
) / 2

if attendance >= 80:
    print("✔ Attendance: Excellent")
elif attendance >= 60:
    print("✔ Attendance: Average")
else:
    print("✔ Attendance: Poor")

if midterm >= 35:
    print("✔ Midterm Score: High")
elif midterm >= 25:
    print("✔ Midterm Score: Average")
else:
    print("✔ Midterm Score: Low")

if assignment_avg >= 80:
    print("✔ Assignments: Complete")
elif assignment_avg >= 60:
    print("✔ Assignments: Average")
else:
    print("✔ Assignments: Weak")

# النصائح
print("\nRecommendations:")

if attendance < 75:
    print("- Increase your attendance to at least 75%.")

if assignment_avg < 70:
    print("- Submit all assignments on time.")

if midterm < 25:
    print("- Focus on studying for the final exam.")

if attendance >= 75 and assignment_avg >= 70 and midterm >= 25:
    print("- Keep up the excellent performance!")