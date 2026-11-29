"""E-commerce website funnel dashboard.

Run with:  streamlit run app.py
Every chart uses a named query from queries.sql.
"""
import plotly.express as px
import plotly.graph_objects as go
import streamlit as st

import db

st.set_page_config(page_title="Website Funnel", layout="wide")


@st.cache_resource
def get_connection():
    return db.connect()


con = get_connection()


def q(name):
    return db.run(con, name)


st.title("Where Do Shoppers Drop Off?")
st.caption("90,400 website visitors, Jan to Apr 2015 (Kaggle: aerodinamicc/ecommerce-website-funnel-analysis)")

funnel = q("funnel_overview")
c1, c2, c3, c4 = st.columns(4)
c1.metric("Visitors", f"{int(funnel.users[0]):,}")
c2.metric("Reached search", f"{int(funnel.users[1]):,}")
c3.metric("Reached payment", f"{int(funnel.users[2]):,}")
c4.metric(f"Purchased ({funnel.pct_of_all_visitors[3]}% of visitors)", f"{int(funnel.users[3]):,}")

st.divider()

left, right = st.columns(2)
with left:
    fig = go.Figure(go.Funnel(y=funnel.page, x=funnel.users, textinfo="value+percent initial"))
    fig.update_layout(title="The funnel")
    st.plotly_chart(fig, width="stretch")
with right:
    device = q("funnel_by_device")
    long = device.melt(id_vars="device",
                       value_vars=["home_to_search_pct", "search_to_payment_pct", "payment_to_purchase_pct"],
                       var_name="step", value_name="pct")
    fig = px.bar(long, x="step", y="pct", color="device", barmode="group",
                 title="Step conversion by device (%)")
    st.plotly_chart(fig, width="stretch")

st.subheader("Something broke in March")
monthly = q("monthly_by_device")
left, right = st.columns(2)
with left:
    fig = px.line(monthly, x="month", y="home_to_search_pct", color="device", markers=True,
                  title="Home to search (%)")
    st.plotly_chart(fig, width="stretch")
with right:
    fig = px.line(monthly, x="month", y="search_to_payment_pct", color="device", markers=True,
                  title="Search to payment (%)")
    st.plotly_chart(fig, width="stretch")

st.write("Mobile users stopped reaching search, and desktop users stopped moving from search to "
         "payment, both starting in March. That points to a site change, not a change in customers.")
