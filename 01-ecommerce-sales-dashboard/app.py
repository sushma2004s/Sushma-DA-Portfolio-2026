"""Olist e-commerce sales dashboard.

Run with:  streamlit run app.py
Every chart uses a named query from queries.sql.
"""
import plotly.express as px
import streamlit as st

import db

st.set_page_config(page_title="E-commerce Sales", layout="wide")


@st.cache_resource
def get_connection():
    return db.connect()


con = get_connection()


def q(name):
    return db.run(con, name)


st.title("E-commerce Sales Dashboard")
st.caption("96k delivered Olist orders, Jan 2017 to Aug 2018 (Kaggle: olistbr/brazilian-ecommerce)")

k = q("kpis").iloc[0]
c1, c2, c3, c4, c5 = st.columns(5)
c1.metric("Revenue (BRL)", f"{k.revenue / 1e6:.1f}M")
c2.metric("Orders", f"{int(k.orders):,}")
c3.metric("Avg order value", f"{k.avg_order_value:.0f}")
c4.metric("Avg review", f"{k.avg_review} / 5")
c5.metric("Delivered late", f"{k.late_delivery_pct}%")

st.divider()

monthly = q("monthly_revenue")
fig = px.bar(monthly, x="month", y="revenue", title="Revenue by month",
             hover_data=["orders", "mom_growth_pct"])
st.plotly_chart(fig, width="stretch")
st.write("The November 2017 spike is Black Friday. Hover a bar to see month-over-month growth.")

left, right = st.columns(2)
with left:
    top_n = st.slider("Categories to show", 5, 15, 10)
    cats = q("top_categories").head(top_n).sort_values("revenue")
    fig = px.bar(cats, x="revenue", y="category", orientation="h", title=f"Top {top_n} categories by revenue")
    st.plotly_chart(fig, width="stretch")
with right:
    states = q("revenue_by_state").head(10)
    fig = px.bar(states, x="state", y="revenue", hover_data=["orders", "avg_delivery_days"],
                 title="Top 10 states by revenue")
    st.plotly_chart(fig, width="stretch")

st.subheader("Late deliveries hurt reviews")
left, right = st.columns(2)
with left:
    st.dataframe(q("delivery_vs_review"), hide_index=True, width="stretch")
    st.dataframe(q("payment_mix"), hide_index=True, width="stretch")
with right:
    fig = px.bar(q("review_by_delivery_days"), x="delivery_time", y="avg_review",
                 title="Average review by delivery time")
    fig.update_yaxes(range=[0, 5])
    st.plotly_chart(fig, width="stretch")
