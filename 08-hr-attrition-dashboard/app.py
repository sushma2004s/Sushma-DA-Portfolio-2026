"""HR attrition dashboard.

Run with:  streamlit run app.py
Every chart uses a named query from queries.sql.
"""
import plotly.express as px
import streamlit as st

import db

st.set_page_config(page_title="HR Attrition", layout="wide")


@st.cache_resource
def get_connection():
    return db.connect()


con = get_connection()


def q(name):
    return db.run(con, name)


st.title("Why Are Employees Leaving?")
st.caption("1,470 employees (Kaggle: pavansubhasht/ibm-hr-analytics-attrition-dataset)")

o = q("overview").iloc[0]
c1, c2, c3, c4 = st.columns(4)
c1.metric("Employees", f"{int(o.employees):,}")
c2.metric("Left the company", f"{int(o.left_company):,}")
c3.metric("Attrition rate", f"{o.attrition_rate_pct}%")
c4.metric("Avg years at company", f"{o.avg_years_at_company}")

st.divider()

left, right = st.columns(2)
with left:
    fig = px.bar(q("by_department"), x="department", y="attrition_rate_pct", text="attrition_rate_pct",
                 title="Attrition rate by department (%)")
    st.plotly_chart(fig, width="stretch")
with right:
    fig = px.bar(q("by_overtime"), x="overtime", y="attrition_rate_pct", text="attrition_rate_pct",
                 title="Overtime vs attrition (%)")
    st.plotly_chart(fig, width="stretch")

roles = q("by_job_role").sort_values("attrition_rate_pct")
fig = px.bar(roles, x="attrition_rate_pct", y="job_role", color="department", orientation="h",
             title="Attrition rate by job role (%)")
st.plotly_chart(fig, width="stretch")

left, mid, right = st.columns(3)
with left:
    fig = px.bar(q("by_tenure"), x="tenure_band", y="attrition_rate_pct", title="By years at company (%)")
    st.plotly_chart(fig, width="stretch")
with mid:
    fig = px.bar(q("by_income_band"), x="income_quartile", y="attrition_rate_pct",
                 title="By income quartile (1 = lowest pay)")
    st.plotly_chart(fig, width="stretch")
with right:
    fig = px.bar(q("by_job_satisfaction"), x="job_satisfaction", y="attrition_rate_pct",
                 title="By job satisfaction (1 = low)")
    st.plotly_chart(fig, width="stretch")

st.subheader("Highest risk group")
st.dataframe(q("high_risk_group"), hide_index=True, width="stretch")
