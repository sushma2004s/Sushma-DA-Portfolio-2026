"""Cafe sales data cleaning report.

Run with:  streamlit run app.py
Every table and chart uses a named query from queries.sql.
"""
import plotly.express as px
import streamlit as st

import db

st.set_page_config(page_title="Cafe Sales Cleaning", layout="wide")


@st.cache_resource
def get_connection():
    return db.connect()


con = get_connection()


def q(name):
    return db.run(con, name)


st.title("Cafe Sales: From Messy to Clean")
st.caption("10,000 raw transactions (Kaggle: ahmedmohamed2003/cafe-sales-dirty-data-for-cleaning-training)")

summary = q("cleaning_summary").iloc[0]
c1, c2, c3, c4 = st.columns(4)
c1.metric("Raw rows", f"{int(summary.raw_rows):,}")
c2.metric("Clean rows", f"{int(summary.clean_rows):,}")
c3.metric("Dropped rows", f"{int(summary.dropped_rows):,}")
c4.metric("Rows kept", f"{summary.pct_kept}%")

st.divider()

st.subheader("1. What was wrong with the raw file")
problems = q("raw_problems_by_column")
fig = px.bar(problems, x="column_name", y=["blank", "error_text", "unknown_text"],
             labels={"value": "rows", "column_name": "", "variable": "problem"})
st.plotly_chart(fig, width="stretch")

left, right = st.columns(2)
with left:
    st.subheader("2. Each item has one price")
    st.write("That's what lets us fill a missing price, quantity or total.")
    st.dataframe(q("menu_prices"), hide_index=True, width="stretch")
with right:
    st.subheader("3. Missing values before and after filling")
    gaps = q("before_after")
    fig = px.bar(gaps, x="column_name", y=["missing_before", "missing_after"], barmode="group",
                 labels={"value": "rows", "column_name": "", "variable": ""})
    st.plotly_chart(fig, width="stretch")

st.divider()
st.subheader("4. Now the data is clean enough to answer questions")
left, right = st.columns(2)
with left:
    items = q("revenue_by_item")
    fig = px.bar(items, x="item", y="revenue", title="Revenue by item")
    st.plotly_chart(fig, width="stretch")
with right:
    months = q("revenue_by_month")
    fig = px.line(months, x="month", y="revenue", markers=True, title="Revenue by month (2023)")
    st.plotly_chart(fig, width="stretch")

clean = q("clean_rows")
st.download_button("Download the clean CSV", clean.to_csv(index=False), "clean_cafe_sales.csv", "text/csv")
