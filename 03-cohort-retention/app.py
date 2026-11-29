"""Cohort retention dashboard.

Run with:  streamlit run app.py
Every chart uses a named query from queries.sql.
"""
import plotly.express as px
import streamlit as st

import db

st.set_page_config(page_title="Cohort Retention", layout="wide")


@st.cache_resource
def get_connection():
    return db.connect()


con = get_connection()


def q(name):
    return db.run(con, name)


st.title("Do Customers Come Back?")
st.caption("Olist Brazilian e-commerce orders, Jan 2017 to Aug 2018 (Kaggle: olistbr/brazilian-ecommerce)")

repeat = q("repeat_rate").iloc[0]
second = q("days_to_second_order").iloc[0]
c1, c2, c3, c4 = st.columns(4)
c1.metric("Customers", f"{int(repeat.customers):,}")
c2.metric("Ever ordered again", f"{repeat.repeat_rate_pct}%")
c3.metric("Median days to 2nd order", f"{second.median_days:.0f}")
c4.metric("2nd orders on the same day", f"{second.same_day / second.customers_with_2nd_order:.0%}")

st.divider()

st.subheader("Retention heatmap")
st.write("Each row is the month a group of customers first ordered. "
         "Each column is how many months later. The number is the % who ordered again that month.")
table = q("retention_table")
heat = table.pivot(index="cohort", columns="month_number", values="retention_pct")
fig = px.imshow(heat, text_auto=".1f", aspect="auto", color_continuous_scale="Blues",
                labels={"x": "months after first order", "y": "cohort", "color": "retention %"})
st.plotly_chart(fig, width="stretch")

left, right = st.columns(2)
with left:
    fig = px.line(q("average_retention_curve"), x="month_number", y="avg_retention_pct", markers=True,
                  title="Average retention by month (%)")
    st.plotly_chart(fig, width="stretch")
with right:
    fig = px.bar(q("cohort_sizes"), x="cohort_month", y="new_customers", title="New customers per month")
    st.plotly_chart(fig, width="stretch")

st.subheader("Repeat rate by state")
st.dataframe(q("repeat_rate_by_state"), hide_index=True, width="stretch")
