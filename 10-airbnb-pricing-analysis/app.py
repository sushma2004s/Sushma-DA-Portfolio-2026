"""NYC Airbnb pricing dashboard.

Run with:  streamlit run app.py
Every chart uses a named query from queries.sql.
"""
import plotly.express as px
import streamlit as st

import db

st.set_page_config(page_title="NYC Airbnb Pricing", layout="wide")


@st.cache_resource
def get_connection():
    return db.connect()


con = get_connection()


def q(name):
    return db.run(con, name)


st.title("NYC Airbnb Pricing and Hosts")
st.caption("48,895 listings from 2019 (Kaggle: dgomonov/new-york-city-airbnb-open-data)")

# KPI row
overview = q("first_look").iloc[0]
c1, c2, c3, c4 = st.columns(4)
c1.metric("Listings", f"{int(overview.listings):,}")
c2.metric("Hosts", f"{int(overview.hosts):,}")
c3.metric("Median price / night", f"${overview.median_price:,.0f}")
c4.metric("Average price / night", f"${overview.avg_price:,.0f}")

st.divider()

left, right = st.columns(2)
with left:
    borough = q("price_by_borough")
    fig = px.bar(borough, x="borough", y="median_price", text="median_price",
                 title="Median price by borough")
    st.plotly_chart(fig, width="stretch")
with right:
    rooms = q("price_by_room_type")
    fig = px.bar(rooms, x="borough", y="median_price", color="room_type", barmode="group",
                 title="Median price by room type")
    st.plotly_chart(fig, width="stretch")

st.subheader("Most expensive neighbourhoods (50+ listings)")
hoods = q("top_neighbourhoods")
fig = px.bar(hoods.sort_values("median_price"), x="median_price", y="neighbourhood",
             orientation="h", color="borough")
st.plotly_chart(fig, width="stretch")

left, right = st.columns(2)
with left:
    st.subheader("Biggest hosts")
    st.dataframe(q("top_hosts"), hide_index=True, width="stretch")
with right:
    st.subheader("Cheaper listings get more reviews")
    bands = q("popularity_by_price_band")
    fig = px.bar(bands, x="price_band", y="avg_reviews_per_month")
    st.plotly_chart(fig, width="stretch")

st.caption("Listings priced at $0 are removed from price charts. Prices are per night in USD.")
