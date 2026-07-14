import streamlit as st
import pandas as pd
import joblib
import matplotlib.pyplot as plt
import shap


# ==========================
# Page Settings
# ==========================

st.set_page_config(
    page_title="Student Performance Prediction",
    page_icon="🎓",
    layout="wide"
)


# ==========================
# Load Models
# ==========================

clf = joblib.load("models/pass_fail.pkl")
reg = joblib.load("models/gpa.pkl")


# ==========================
# Load Dataset
# ==========================

@st.cache_data
def load_data():
    return pd.read_csv("students_data.csv")


df = load_data()



# ==========================
# Sidebar
# ==========================

st.sidebar.title("🎓 Student AI Predictor")


page = st.sidebar.radio(
    "Choose Page",
    [
        "Prediction",
        "Dashboard"
    ]
)


st.sidebar.success(
    "Machine Learning Project"
)


st.sidebar.write(
"""
### Features

✅ Pass / Fail Prediction

✅ GPA Prediction

✅ Confidence Score

✅ Risk Level

✅ Smart Recommendations

✅ Student Dashboard
"""
)


st.sidebar.markdown("---")


st.sidebar.info(
    "Developed using Python, Streamlit and Random Forest."
)



# ==================================================
#                 PREDICTION PAGE
# ==================================================

if page == "Prediction":


    st.title(
        "🎓 Student Performance Prediction System"
    )


    st.write(
        "Select a student and predict academic performance."
    )


    st.markdown("---")


    st.header(
        "👨‍🎓 Select Student"
    )


    student_id = st.selectbox(
        "Choose Student ID",
        df["Student_ID"]
    )


    student_data = df[
        df["Student_ID"] == student_id
    ].iloc[0]



    # Get student features

    attendance = student_data["Attendance"]

    assignment1 = student_data["Assignment1"]

    assignment2 = student_data["Assignment2"]

    quiz1 = student_data["Quiz1"]

    quiz2 = student_data["Quiz2"]

    midterm = student_data["Midterm"]

    final = student_data["Final"]

    previous_gpa = student_data["Previous_GPA"]



    # Display Student Info

    st.subheader(
        "📋 Student Information"
    )


    col1, col2 = st.columns(2)


    with col1:

        st.write(
        f"""
        **Student ID:** {student_id}

        **Attendance:** {attendance}%

        **Assignment 1:** {assignment1}

        **Assignment 2:** {assignment2}

        **Quiz 1:** {quiz1}

        **Quiz 2:** {quiz2}
        """
        )


    with col2:

        st.write(
        f"""
        **Midterm:** {midterm}

        **Final:** {final}

        **Previous GPA:** {previous_gpa}

        **Current Status:** {student_data["Status"]}

        **Actual GPA:** {student_data["GPA"]}
        """
        )



    st.markdown("---")



    if st.button("🔍 Predict"):



        student = pd.DataFrame(
            [{
                "Attendance": attendance,
                "Assignment1": assignment1,
                "Assignment2": assignment2,
                "Quiz1": quiz1,
                "Quiz2": quiz2,
                "Midterm": midterm,
                "Final": final,
                "Previous_GPA": previous_gpa
            }]
        )



        status = clf.predict(student)[0]


        gpa = reg.predict(student)[0]


        confidence = (
            clf.predict_proba(student).max()
            * 100
        )



        st.header(
            "Prediction Result"
        )



        if status == "Pass":

            st.success(
                f"✅ Prediction: {status}"
            )

        else:

            st.error(
                f"❌ Prediction: {status}"
            )



        st.info(
            f"🎯 Confidence: {confidence:.2f}%"
        )


        st.progress(
            int(confidence)
        )


        st.info(
            f"📚 Expected GPA: {gpa:.2f}"
        )           # ==========================
        # SHAP Explainability
        # ==========================

        st.subheader(
            "🔍 Why this prediction?"
        )


        try:

            explainer = shap.TreeExplainer(clf)

            shap_values = explainer.shap_values(student)


            if isinstance(shap_values, list):

                impact_values = shap_values[1][0]

            elif len(shap_values.shape) == 3:

                impact_values = shap_values[0][:, 1]

            else:

                impact_values = shap_values[0]



            shap_result = pd.DataFrame(
                {
                    "Feature": student.columns,
                    "Impact": impact_values
                }
            )


            shap_result["Importance"] = (
                shap_result["Impact"].abs()
            )


            shap_result = shap_result.sort_values(
                "Importance",
                ascending=False
            )


            st.dataframe(
                shap_result[
                    [
                        "Feature",
                        "Impact"
                    ]
                ],
                use_container_width=True
            )


            fig, ax = plt.subplots()


            ax.bar(
                shap_result["Feature"],
                shap_result["Impact"]
            )


            plt.xticks(
                rotation=45
            )


            st.pyplot(fig)



        except Exception as e:

            st.error(
                f"SHAP Error: {e}"
            )



        # ==========================
        # Risk Level
        # ==========================

        st.subheader(
            "⚠ Risk Level"
        )


        if gpa >= 3:

            st.success(
                "🟢 Low Risk - Good performance"
            )


        elif gpa >= 2:

            st.warning(
                "🟡 Medium Risk - Needs improvement"
            )


        else:

            st.error(
                "🔴 High Risk - Student needs support"
            )



        # Reasons

        st.subheader(
            "Reasons"
        )


        assignment_avg = (
            assignment1 + assignment2
        ) / 2



        if attendance < 60:

            st.error(
                "❌ Low Attendance"
            )

        elif attendance < 80:

            st.warning(
                "⚠ Average Attendance"
            )

        else:

            st.success(
                "✅ Good Attendance"
            )



        if midterm < 25:

            st.error(
                "❌ Low Midterm Score"
            )

        else:

            st.success(
                "✅ Good Midterm Score"
            )



        if assignment_avg < 60:

            st.error(
                "❌ Weak Assignment Performance"
            )

        else:

            st.success(
                "✅ Good Assignment Performance"
            )



        # Recommendations

        st.subheader(
            "💡 Recommendations"
        )


        if attendance < 75:

            st.write(
                "📌 Increase attendance above 75%"
            )


        if assignment_avg < 70:

            st.write(
                "📌 Improve assignment scores"
            )


        if midterm < 25:

            st.write(
                "📌 Review weak topics before final exam"
            )


        if (
            attendance >= 75
            and assignment_avg >= 70
            and midterm >= 25
        ):

            st.success(
                "🎉 Keep the current performance"
            )



        # Chart

        st.subheader(
            "📊 Student Performance Chart"
        )


        chart_data = pd.DataFrame(
            {
                "Feature":
                [
                    "Attendance",
                    "Assignment1",
                    "Assignment2",
                    "Quiz1",
                    "Quiz2",
                    "Midterm",
                    "Final"
                ],

                "Score":
                [
                    attendance,
                    assignment1,
                    assignment2,
                    quiz1*5,
                    quiz2*5,
                    midterm*2,
                    final
                ]
            }
        )


        st.bar_chart(
            chart_data.set_index("Feature")
        )



# ==================================================
#                 DASHBOARD PAGE
# ==================================================

else:


    st.title(
        "📊 Student Performance Dashboard"
    )


    st.write(
        "Analysis of all students"
    )


    col1,col2,col3 = st.columns(3)


    col1.metric(
        "👨‍🎓 Total Students",
        len(df)
    )


    col2.metric(
        "📈 Average GPA",
        round(df["GPA"].mean(),2)
    )


    col3.metric(
        "✅ Pass Rate",
        str(
            round(
                (df["Status"]=="Pass").mean()*100,
                2
            )
        )+"%"
    )



    st.markdown("---")



    st.subheader(
        "Pass / Fail Distribution"
    )


    st.bar_chart(
        df["Status"].value_counts()
    )



    st.subheader(
        "GPA Distribution"
    )


    fig,ax = plt.subplots()


    ax.hist(
        df["GPA"],
        bins=10
    )


    ax.set_xlabel("GPA")

    ax.set_ylabel("Students")


    st.pyplot(fig)



    st.subheader(
        "Average Performance"
    )


    performance = df[
        [
            "Attendance",
            "Assignment1",
            "Assignment2",
            "Quiz1",
            "Quiz2",
            "Midterm",
            "Final"
        ]
    ].mean()


    st.bar_chart(
        performance
    )



    st.subheader(
        "Students Data"
    )


    st.dataframe(
        df,
        use_container_width=True
    )



    st.subheader(
        "🔍 Student Profile"
    )


    selected_id = st.selectbox(
        "Choose Student ID",
        df["Student_ID"]
    )


    student = df[
        df["Student_ID"] == selected_id
    ]


    st.dataframe(
        student,
        use_container_width=True
    )


    