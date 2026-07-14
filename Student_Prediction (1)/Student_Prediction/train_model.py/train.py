import pandas as pd
df = pd.read_csv("students_data.csv")
print(df.head())
print(df.info())
print(df.describe())
features = [
    "Attendance",
    "Assignment1",
    "Assignment2",
    "Quiz1",
    "Quiz2",
    "Midterm",
    "Final",
    "Previous_GPA"
]

X = df[features]

y_status = df["Status"]
y_gpa = df["GPA"]
from sklearn.model_selection import train_test_split

X_train, X_test, y_train, y_test = train_test_split(
    X,
    y_status,
    test_size=0.2,
    random_state=42
)
from sklearn.ensemble import RandomForestClassifier
clf = RandomForestClassifier(random_state=42)
clf.fit(X_train, y_train)
from sklearn.metrics import accuracy_score
pred = clf.predict(X_test)
print("Accuracy:", accuracy_score(y_test, pred))
from sklearn.ensemble import RandomForestRegressor

X_train, X_test, y_train, y_test = train_test_split(
    X,
    y_gpa,
    test_size=0.2,
    random_state=42
)

reg = RandomForestRegressor(random_state=42)

reg.fit(X_train, y_train)
import joblib

joblib.dump(clf, "models/pass_fail.pkl")
joblib.dump(reg, "models/gpa.pkl")
