"""Supply chain late delivery dashboard.

Run with:  streamlit run app.py
Every chart uses a named query from queries.sql.
"""
import plotly.express as px
import streamlit as st

import db

st.set_page_config(page_title="Late Deliveries", layout="wide")


@st.cache_resource
def get_connection():
    return db.connect()


con = get_connection()


def q(name):
    return db.run(con, name)


st.title("Why Are Most Orders Late?")
st.caption("62,897 shipped orders, 2015 to 2018 "
           "(Kaggle: shashwatwork/dataco-smart-supply-chain-for-big-data-analysis)")

o = q("overview").iloc[0]
c1, c2, c3, c4 = st.columns(4)
c1.metric("Orders shipped", f"{int(o.orders):,}")
c2.metric("Late rate", f"{o.late_rate_pct}%")
c3.metric("Avg days promised", f"{o.avg_days_promised}")
c4.metric("Avg days actual", f"{o.avg_days_to_ship}")

st.divider()

left, right = st.columns(2)
with left:
    modes = q("late_by_shipping_mode")
    fig = px.bar(modes, x="shipping_mode", y="late_rate_pct", text="late_rate_pct",
                 title="Late rate by shipping mode (%)")
    st.plotly_chart(fig, width="stretch")
with right:
    fig = px.bar(modes, x="shipping_mode", y=["avg_days_promised", "avg_days_actual"], barmode="group",
                 title="Days promised vs days taken", labels={"value": "days", "variable": ""})
    st.plotly_chart(fig, width="stretch")

grid = q("late_by_region_and_mode").pivot(index="region", columns="shipping_mode", values="late_rate_pct")
fig = px.imshow(grid, text_auto=".0f", aspect="auto", color_continuous_scale="Reds",
                title="Late rate by region and shipping mode (%)")
st.plotly_chart(fig, width="stretch")
st.write("Every region looks the same. Late deliveries follow the shipping mode, not the location.")

left, right = st.columns(2)
with left:
    fig = px.line(q("late_by_month"), x="month", y="late_rate_pct", title="Late rate by month (%)")
    fig.update_yaxes(range=[0, 100])
    st.plotly_chart(fig, width="stretch")
with right:
    whatif = q("what_if_promise")
    fig = px.bar(whatif, x="shipping_mode", y=["late_rate_now_pct", "late_rate_with_1_extra_day_pct"],
                 barmode="group", title="What if we promised 1 extra day?",
                 labels={"value": "late %", "variable": ""})
    st.plotly_chart(fig, width="stretch")
