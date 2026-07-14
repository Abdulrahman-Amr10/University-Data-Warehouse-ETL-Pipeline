import joblib

model = joblib.load("models/pass_fail.pkl")

print(type(model))