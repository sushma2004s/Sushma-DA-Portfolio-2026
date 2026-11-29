# 6. Credit Card Fraud Detection in SQL

Find patterns in fraudulent card transactions, then build and grade a simple fraud rule in plain SQL.

**Level:** Beginner+ | **Time:** 1 week | **Skills:** imbalanced data, CASE scoring, confusion matrix, precision and recall in SQL

![Dashboard](screenshots/dashboard.png)

## The business question

The fraud team reviews flagged transactions by hand. They want a simple rule that:

- catches most fraud
- doesn't flood them with false alarms
- can be explained to the business, so no black-box model

## The data

[Credit Card Fraud Detection](https://www.kaggle.com/datasets/mlg-ulb/creditcardfraud) on Kaggle.
284,807 transactions by European cardholders over 2 days, one file: `creditcard.csv` (about 150 MB).

- `Class`: 1 = fraud, 0 = normal
- `Amount`: transaction amount
- `Time`: seconds since the first transaction
- `V1` to `V28`: features the bank anonymised for privacy. You can't know what they mean,
  but you can measure which ones separate fraud from normal.

## Steps

1. **Get the data.** Run `python get_data.py`, or download from the link above and unzip into `data/`.
2. **Run the analysis.** Run `python db.py` and read `queries.sql`:
   - `overview`: how rare fraud is
   - `amount_by_class` and `fraud_by_amount_band`: does amount matter?
   - `fraud_by_hour`: does time matter?
   - `signal_strength`: which hidden features differ most for fraud
   - `setup_score_transactions`: the rule. One point per warning sign, flag at 2 or more
   - `risk_points_breakdown`, `confusion_matrix`, `rule_scorecard`: grade it
3. **Open the dashboard.** Run `streamlit run app.py`.
4. **Tune the rule.** Change the thresholds in `setup_score_transactions`, rerun, and see
   how precision and recall move. Write down the trade-off.

## What you should find

- Fraud is **0.173%** of transactions (492 of 284,807). A model that says "never fraud" would be
  99.8% accurate and useless. That's why you use precision and recall.
- The median fraud is **$9.25**, smaller than the median normal transaction ($22). Fraudsters often test cards with small amounts.
- Fraud rate is highest under $1 (0.41%) and over $500 (0.37%).
- Fraud rate jumps in the early hours (up to 1.7% at hour 2) when normal shopping is quiet.
- V14, V17, V12 and V10 are the strongest warning signs.
- The 4-point rule catches **77.6% of fraud** (recall) and **81.3% of flags are real fraud** (precision).
  That's 382 caught, 110 missed and 88 false alarms out of 284,807.

## Put it on your resume

- Built an explainable fraud-scoring rule in SQL on 284,807 card transactions that caught 77.6% of fraud with 81.3% precision
- Calculated a confusion matrix, precision and recall in pure SQL, and showed why accuracy is misleading when only 0.17% of transactions are fraud

## Interview questions to prepare

- Why is accuracy a bad metric here?
- If the fraud team can only review 100 flags a day, would you tune for precision or recall?
- Your thresholds came from the same data you graded on. Why is that a problem, and how would you fix it?
- Fraud happens more at night here. Why might that be?

## Make it yours

- Split the data by `Time` into a first day and a second day. Pick thresholds on day 1 and grade on day 2.
- Add a slider to the dashboard that changes the flag threshold and shows precision and recall live.
- Train a logistic regression in scikit-learn and compare it with your SQL rule.
- Put a money value on it: fraud amount caught vs the cost of reviewing false alarms.
