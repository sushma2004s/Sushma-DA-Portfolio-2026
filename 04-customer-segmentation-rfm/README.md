# 4. Customer Segmentation with RFM

Score every customer on how recently, how often and how much they buy, then group them into segments marketing can act on.

**Level:** Beginner+ | **Time:** 1 week | **Skills:** cleaning rules, date maths, NTILE scoring, CASE segments, Pareto analysis

![Dashboard](screenshots/dashboard.png)

## The business question

A UK online gift shop wants to stop sending the same email to everyone. The marketing lead asks:

- Who are our best customers?
- Who used to buy a lot but has gone quiet?
- How much of our revenue comes from a small group?

RFM is the standard way to answer this:

- **Recency**: days since their last order (lower is better)
- **Frequency**: how many orders they placed
- **Monetary**: how much they spent

## The data

[E-Commerce Data (UCI Online Retail)](https://www.kaggle.com/datasets/carrie1/ecommerce-data) on Kaggle.
541,909 order lines from December 2010 to December 2011, one file: `data.csv`.

Columns: `InvoiceNo`, `StockCode`, `Description`, `Quantity`, `InvoiceDate`, `UnitPrice`, `CustomerID`, `Country`.

The file isn't saved as UTF-8, so `get_data.py` re-saves it once. If you download by hand,
still run `python get_data.py` afterwards. It skips the download and just fixes the file.

## Steps

1. **Get the data.** Run `python get_data.py`.
2. **Clean it.** Read `setup_2_clean_sales`. It removes rows with no customer ID, cancellations
   (invoice numbers starting with C) and returns (quantity or price of 0 or less).
3. **Build the RFM table.** Read `setup_3_rfm`. It works out R, F and M for each customer,
   scores each from 1 to 5 with `NTILE(5)`, then names the segments with `CASE`.
4. **Run the analysis.** Run `python db.py` and read the results:
   - `cleaning_check`: how much the cleaning removed
   - `rfm_sample`: what the RFM table looks like
   - `segment_summary`: the main result
   - `pareto_check`: do 20% of customers bring in 80% of revenue?
   - `segments_by_country` and `at_risk_customers`: lists marketing can use
5. **Open the dashboard.** Run `streamlit run app.py`.
6. **Write one action per segment.** For example, "Champions: early access to new products".

## What you should find

- Cleaning removes 135,080 rows with no customer ID and 9,288 cancellations, leaving **397,884 lines and 4,338 customers**.
- **Champions are 25.8% of customers but bring in 65.8% of revenue.**
- The top 20% of spenders bring in **74.6% of revenue**, close to the 80/20 rule.
- 171 customers are "Big spenders at risk". They spent a lot but haven't ordered in about 160 days on average.
- 29.6% of customers are "Lost" and bring in only 4.9% of revenue.
- Outside the UK, France (30) and Germany (28) have the most Champions.

## Put it on your resume

- Segmented 4,338 customers with RFM analysis in SQL and found that Champions (26% of customers) drive 66% of revenue
- Built a list of 171 high-value at-risk customers for a win-back campaign, and a Streamlit dashboard comparing each segment's share of customers and revenue

## Interview questions to prepare

- Why did you remove rows with no customer ID? What does that cost you?
- Why NTILE and not fixed cut-offs like "more than 5 orders"?
- Many customers have exactly 1 order. What does NTILE do with ties like that?
- What would you tell marketing to do with each segment?

## Make it yours

- Try fixed thresholds instead of NTILE and compare the segments you get.
- Use a scatter plot of recency vs monetary, coloured by segment.
- Add a "what's this segment worth" column: average revenue per customer.
- Cluster customers with k-means in scikit-learn and compare with your rule-based segments.
