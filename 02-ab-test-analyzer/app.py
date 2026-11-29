"""A/B test results dashboard.

Run with:  streamlit run app.py
Every chart uses a named query from queries.sql.
"""
import math

import plotly.express as px
import streamlit as st

import db

st.set_page_config(page_title="A/B Test Results", layout="wide")


@st.cache_resource
def get_connection():
    return db.connect()


con = get_connection()


def q(name):
    return db.run(con, name)


st.title("Did the Ads Work?")
st.caption("588,101 users split into an ad group and a control group (Kaggle: faviovaz/marketing-ab-testing)")

test = q("significance_test").iloc[0]
# Two-sided p-value from the z-score. erfc is the standard normal tail, built into Python.
p_value = math.erfc(abs(test.z_score) / math.sqrt(2))

c1, c2, c3, c4 = st.columns(4)
c1.metric("Ad group conversion", f"{test.ad_rate_pct}%")
c2.metric("Control (PSA) conversion", f"{test.psa_rate_pct}%")
c3.metric("Relative lift", f"+{test.relative_lift_pct}%")
c4.metric("p-value", f"{p_value:.1e}")

if p_value < 0.05:
    st.success(f"Significant (z = {test.z_score}). The ads drove about "
               f"{int(test.extra_conversions_from_ads):,} extra purchases. Recommendation: keep the campaign.")
else:
    st.warning(f"Not significant (z = {test.z_score}). The difference could be luck.")

st.subheader("Check the test first")
st.dataframe(q("sanity_checks"), hide_index=True, width="stretch")

st.divider()

left, right = st.columns(2)
with left:
    days = q("by_day")
    fig = px.bar(days, x="most_ads_day", y=["ad_rate_pct", "psa_rate_pct"], barmode="group",
                 title="Conversion by day of most ads (%)", labels={"value": "%", "variable": ""})
    st.plotly_chart(fig, width="stretch")
with right:
    fig = px.line(q("by_hour"), x="hour", y="conversion_rate_pct", markers=True,
                  title="Ad group conversion by hour (%)")
    st.plotly_chart(fig, width="stretch")

bands = q("by_ads_seen")
fig = px.bar(bands, x="ads_seen_band", y=["ad_rate_pct", "psa_rate_pct"], barmode="group",
             title="Conversion by number of ads seen (%)", labels={"value": "%", "variable": ""})
st.plotly_chart(fig, width="stretch")
st.write("The gap is biggest between 50 and 199 ads. Above 200 the two groups convert the same, "
         "so extra ads past that point may be wasted spend.")
