"""Credit card fraud dashboard.

Run with:  streamlit run app.py
Every chart uses a named query from queries.sql.
"""
import plotly.express as px
import streamlit as st

import db

st.set_page_config(page_title="Card Fraud", layout="wide")


@st.cache_resource
def get_connection():
    return db.connect()


con = get_connection()


def q(name):
    return db.run(con, name)


st.title("Catching Card Fraud with SQL Rules")
st.caption("284,807 card transactions over 2 days (Kaggle: mlg-ulb/creditcardfraud)")

o = q("overview").iloc[0]
score = q("rule_scorecard").iloc[0]
c1, c2, c3, c4 = st.columns(4)
c1.metric("Transactions", f"{int(o.transactions):,}")
c2.metric(f"Fraud ({o.fraud_rate_pct}% of all)", f"{int(o.fraud_transactions):,}")
c3.metric("Fraud caught by rule (recall)", f"{score.recall_pct}%")
c4.metric("Flags that were real fraud (precision)", f"{score.precision_pct}%")

st.divider()

left, right = st.columns(2)
with left:
    fig = px.bar(q("fraud_by_amount_band"), x="amount_band", y="fraud_rate_pct",
                 title="Fraud rate by amount (%)")
    st.plotly_chart(fig, width="stretch")
with right:
    fig = px.line(q("fraud_by_hour"), x="hour_of_day", y="fraud_rate_pct", markers=True,
                  title="Fraud rate by hour (%)")
    st.plotly_chart(fig, width="stretch")

left, right = st.columns(2)
with left:
    signals = q("signal_strength")
    long = signals.melt(id_vars="feature", var_name="group", value_name="average")
    fig = px.bar(long, x="feature", y="average", color="group", barmode="group",
                 title="Warning signs: fraud vs normal averages")
    st.plotly_chart(fig, width="stretch")
with right:
    fig = px.bar(q("risk_points_breakdown"), x="risk_points", y="fraud_rate_pct",
                 title="Fraud rate by risk points (flag at 2+)")
    st.plotly_chart(fig, width="stretch")

st.subheader("How the rule did")
st.dataframe(q("confusion_matrix"), hide_index=True, width="stretch")
st.write(f"The rule catches {score.fraud_amount_caught_pct}% of the money lost to fraud.")
