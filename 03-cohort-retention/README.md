# 3. Cohort Retention Analysis

Group customers by the month they first ordered, then track how many come back in the months after.

**Level:** Intermediate | **Time:** 1 week | **Skills:** cohorts, DATE_TRUNC, DATE_DIFF, ROW_NUMBER, self-joins, retention heatmaps

![Dashboard](screenshots/dashboard.png)

## The business question

The growth team at Olist, a Brazilian online marketplace, sees orders going up every month.
The CEO asks: "Is that because customers love us and come back, or are we just buying new ones?"

- How many customers ever place a second order?
- Of each month's new customers, what % come back 1, 2, 3... months later?
- How long does it take people to come back?

## The data

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) on Kaggle.
About 100,000 orders from 2016 to 2018. This project uses two of the files:

- `olist_orders_dataset.csv`: one row per order, with purchase time and status
- `olist_customers_dataset.csv`: links each order's `customer_id` to the real person

**The trap:** Olist gives every order a new `customer_id`. The real person is
`customer_unique_id`. If you use `customer_id`, everyone looks like a one-time buyer.

## Steps

1. **Get the data.** Run `python get_data.py`, or download from the link above and unzip into `data/`.
2. **Build the cohorts.** Read the two `setup_` queries:
   - `setup_1_customer_orders`: join orders to the real customer, Jan 2017 to Aug 2018
   - `setup_2_cohorts`: find each customer's first month and count months since
3. **Run the analysis.** Run `python db.py` and read `queries.sql`:
   - `repeat_rate`: the headline number
   - `cohort_sizes`: new customers per month
   - `retention_table`: the cohort table
   - `average_retention_curve`: retention by month, averaged over cohorts
   - `days_to_second_order`: how long people take to come back
   - `repeat_rate_by_state`: any regional differences
4. **Open the dashboard.** Run `streamlit run app.py` and look at the heatmap.
5. **Answer the CEO's question** in two sentences.

## What you should find

This project's main finding is a bad one, and that's what makes it a good interview story.

- Only **3.0%** of customers ever order again (2,875 of 94,707).
- Month 1 retention averages **0.48%**, and it never goes above 1% for any cohort.
- Of the customers who did order twice, **30% placed the second order on the same day**.
  That's probably a split basket, not a real return visit.
- The median time to a second order is 28 days.
- Repeat rates are low everywhere, from 1.6% to 3.4% across states.
- **Answer for the CEO:** growth is almost entirely new customers. Retention is close to zero.

## Put it on your resume

- Built monthly cohort retention tables in SQL for 94,707 customers and showed that only 3% ever reorder, so growth was driven by acquisition, not loyalty
- Found that 30% of repeat orders were same-day split baskets, so real retention was lower than the headline number

## Interview questions to prepare

- Why did you use `customer_unique_id` and not `customer_id`?
- Why does the average retention curve only count cohorts old enough to reach that month?
- Retention is near zero. Is this a broken business? (Think: what do people buy on Olist?)
- What would you test to improve retention?

## Make it yours

- Recalculate retention without same-day second orders. How much lower is it?
- Compare retention by product category. Do some categories bring people back?
- Look at the first order's review score. Do happy customers come back more?
- Repeat the analysis on revenue retention instead of customer retention.
