# 5. Supply Chain Late Delivery Analysis

Work out why more than half of all orders arrive late, and show that the fix is simpler than it looks.

**Level:** Beginner+ | **Time:** 1 week | **Skills:** cleaning column names, rolling item rows up to orders, rates by segment, heatmaps, what-if analysis

![Dashboard](screenshots/dashboard.png)

## The business question

The operations director at an online sports and outdoors retailer says customers keep
complaining about late deliveries. They ask:

- How many orders are late?
- Is it a particular region, warehouse market or shipping option?
- What should we change first?

## The data

[DataCo Smart Supply Chain](https://www.kaggle.com/datasets/shashwatwork/dataco-smart-supply-chain-for-big-data-analysis) on Kaggle.
180,519 order item rows (about 65,000 orders) from 2015 to 2018. The file you need is
`DataCoSupplyChainDataset.csv`. Ignore `tokenized_access_logs.csv`.

Useful columns: `Shipping Mode`, `Days for shipping (real)`, `Days for shipment (scheduled)`,
`Late_delivery_risk`, `Market`, `Order Region`, `Delivery Status`, `Sales`.

The file isn't saved as UTF-8, so `get_data.py` re-saves it once. If you download by hand,
still run `python get_data.py` afterwards. It skips the download and just fixes the file.

## Steps

1. **Get the data.** Run `python get_data.py`.
2. **Understand the grain.** One row is one *item*, not one order. `setup_2_orders` rolls items
   up to one row per order, and removes cancelled orders. Getting this right is half the project.
3. **Run the analysis.** Run `python db.py` and read `queries.sql`:
   - `overview`: the headline late rate
   - `late_by_shipping_mode`: promised vs actual days
   - `late_by_market` and `late_by_region_and_mode`: is it a location problem?
   - `late_by_month`: is it getting worse?
   - `late_vs_profit` and `late_by_segment`: who it affects
   - `what_if_promise`: what if we promised one more day?
4. **Open the dashboard.** Run `streamlit run app.py`.
5. **Write one recommendation** with a number attached.

## What you should find

- **57.3%** of shipped orders arrive late.
- It's not a location problem. Every market is between 56.5% and 57.7% late.
- It's a promise problem:
  - **First Class** promises 1 day and always takes 2, so it's late **100%** of the time
  - **Second Class** promises 2 days and averages 4, so it's late 80% of the time
  - **Standard Class** promises 4 days and averages 4, so it's late 40% of the time
- If every mode promised one extra day, First Class would go from 100% late to **0%**, and Same Day from 48% to 0%.
- The late rate is flat from 2015 to 2018, so nothing has been done about it.

## Put it on your resume

- Analysed 62,897 orders across 5 markets and found the 57% late-delivery rate came from shipping promises, not regions: First Class was late 100% of the time against a 1-day promise
- Built a what-if analysis showing that adding one day to delivery promises would cut First Class late deliveries from 100% to 0%, and presented it in a Streamlit dashboard

## Interview questions to prepare

- Why did you roll item rows up to orders before calculating the late rate?
- Why did you remove cancelled orders?
- Changing the promise is "cheating". Is it? What does the customer actually care about?
- What data would you need to fix Second Class properly, instead of just changing the promise?

## Make it yours

- Find the regions where Standard Class is worst and dig into them.
- Estimate the cost: if late orders get more refunds, what's the bill?
- Add a map of late rates by `Order Country`.
- Rebuild the heatmap in Power BI or Tableau.
