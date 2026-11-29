"""Customer segmentation (RFM) dashboard.

Run with:  streamlit run app.py
Every chart uses a named query from queries.sql.
"""
import plotly.express as px
import streamlit as st

import db

st.set_page_config(page_title="Customer Segments", layout="wide")


@st.cache_resource
def get_connection():
    return db.connect()


con = get_connection()


def q(name):
    return db.run(con, name)


st.title("Who Are Our Best Customers?")
st.caption("UK online gift retailer, Dec 2010 to Dec 2011 (Kaggle: carrie1/ecommerce-data)")

check = q("cleaning_check").iloc[0]
segments = q("segment_summary")
champions = segments[segments.segment == "1. Champions"].iloc[0]
c1, c2, c3, c4 = st.columns(4)
c1.metric("Customers", f"{int(check.customers):,}")
c2.metric("Clean order lines", f"{int(check.clean_rows):,}")
c3.metric("Champions", f"{champions.pct_of_customers}% of customers")
c4.metric("Champions' share of revenue", f"{champions.pct_of_revenue}%")

st.divider()

left, right = st.columns(2)
with left:
    long = segments.melt(id_vars="segment", value_vars=["pct_of_customers", "pct_of_revenue"],
                         var_name="measure", value_name="pct")
    fig = px.bar(long, x="pct", y="segment", color="measure", barmode="group", orientation="h",
                 title="Share of customers vs share of revenue (%)")
    fig.update_yaxes(categoryorder="category descending")
    st.plotly_chart(fig, width="stretch")
with right:
    pareto = q("pareto_check")
    fig = px.bar(pareto, x="spend_group_1_is_top_20pct", y="pct_of_revenue", text="pct_of_revenue",
                 title="Revenue by customer spend group (1 = top 20%)",
                 labels={"spend_group_1_is_top_20pct": "spend group"})
    st.plotly_chart(fig, width="stretch")

st.subheader("Segment details")
st.dataframe(segments, hide_index=True, width="stretch")

left, right = st.columns(2)
with left:
    st.subheader("Big spenders at risk")
    st.write("High spend, no order in a long time. Send these to marketing first.")
    st.dataframe(q("at_risk_customers"), hide_index=True, width="stretch")
with right:
    st.subheader("Top countries outside the UK")
    st.dataframe(q("segments_by_country"), hide_index=True, width="stretch")
