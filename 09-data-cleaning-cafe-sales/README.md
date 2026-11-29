# 9. End-to-End Data Cleaning: Cafe Sales

Take a deliberately messy sales file, clean it step by step in SQL, and prove the result can be trusted.

**Level:** Beginner | **Time:** 1 weekend | **Skills:** data profiling, TRY_CAST, NULLIF, COALESCE, joins, data quality reporting

![Dashboard](screenshots/dashboard.png)

## The business question

A cafe owner exported a year of sales from the till, and it's a mess. Blank cells, "ERROR",
"UNKNOWN", and numbers saved as text. They want to know which items make the most money,
but nobody trusts the file.

Your job: clean it, explain every decision, and say how much of the data you could save.

Most analyst time goes on cleaning, and most portfolios skip it. This project shows you can do it.

## The data

[Cafe Sales Dirty Data for Cleaning Training](https://www.kaggle.com/datasets/ahmedmohamed2003/cafe-sales-dirty-data-for-cleaning-training) on Kaggle.
10,000 transactions from 2023, one file: `dirty_cafe_sales.csv`.

Columns: `Transaction ID`, `Item`, `Quantity`, `Price Per Unit`, `Total Spent`,
`Payment Method`, `Location`, `Transaction Date`.

## Steps

1. **Get the data.** Run `python get_data.py`, or download from the link above and unzip into `data/`.
2. **Look at it first.** Open the CSV and find 5 different kinds of problems by eye.
3. **Follow the cleaning pipeline.** Read the `setup_` queries in `queries.sql`, in order:
   - `setup_1_load_raw`: load everything as text so nothing gets lost
   - `setup_2_typed`: turn junk into NULL, and text into numbers and dates
   - `setup_3_menu`: each item has one price, so build a menu from the good rows
   - `setup_4_filled`: fill gaps using `total = quantity x price`
   - `setup_5_clean`: keep only rows that are now complete
4. **Run the checks.** Run `python db.py` and read `raw_problems_by_column`, `menu_prices`,
   `cleaning_summary` and `before_after`.
5. **Open the dashboard.** Run `streamlit run app.py`. You can download the clean CSV from it.
6. **Write a cleaning log**: a short list of every rule you applied and why. Interviewers love this.

## What you should find

- **Location** is the worst column: 39.6% blank, ERROR or UNKNOWN. **Payment Method** is 31.8%.
- There are no duplicate transaction IDs.
- Every item sells at exactly one price (Salad $5, Coffee $2, Cookie $1 and so on). That one fact
  lets you rebuild most missing prices, quantities and totals.
- Missing prices drop from **533 to 6** after filling, and missing items from **969 to 480**.
  Items can only be filled when the price is unique. $3 could be Cake or Juice, so those stay unknown.
- Dates can't be worked out from anything else, so the 460 rows with no valid date are dropped.
- Final result: **9,064 of 10,000 rows kept (90.6%)**.
- Salad brings in the most revenue (22.8%), even though Coffee sells the most units.

## Put it on your resume

- Cleaned a 10,000-row sales dataset in SQL, fixing blanks, placeholder errors and bad types, and recovered 90.6% of rows by rebuilding missing values from business rules
- Built a data quality report showing problems per column before and after cleaning, and delivered a clean dataset with a written cleaning log

## Interview questions to prepare

- Why did you load every column as text first?
- When did you fill a missing value, and when did you drop the row? Why?
- Why didn't you fill a missing item when the price was $3 or $4?
- You kept rows with an unknown payment method. Why is that fine for a revenue analysis?
- How would you stop this mess happening again at the till?

## Make it yours

- Do the same cleaning in pandas and compare the two approaches.
- Write tests that fail if the clean table ever has a NULL or a negative total.
- Flag rows where `quantity x price` doesn't equal `total`, instead of trusting the total.
- Find another messy dataset (search Kaggle for "dirty data") and reuse your pipeline.
