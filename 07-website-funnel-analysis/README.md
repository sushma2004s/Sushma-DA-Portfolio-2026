# 7. Website Funnel Analysis

Track shoppers from the home page to purchase, find where they drop off, and spot what broke.

**Level:** Beginner | **Time:** 1 weekend | **Skills:** LEFT JOIN, funnel metrics, LAG, FIRST_VALUE, segment comparison, trend analysis

![Dashboard](screenshots/dashboard.png)

## The business question

The e-commerce team says sales fell this spring. The product manager asks:

- How many visitors make it to each step: home, search, payment, purchase?
- Which step loses the most people?
- Is it different on mobile and desktop?
- Did something change over time?

## The data

[E-commerce Website Funnel Analysis](https://www.kaggle.com/datasets/aerodinamicc/ecommerce-website-funnel-analysis) on Kaggle.
90,400 visitors from January to April 2015, split across 5 small files:

- `user_table.csv`: every visitor, with date, device and sex
- `home_page_table.csv`, `search_page_table.csv`, `payment_page_table.csv`,
  `payment_confirmation_table.csv`: the users who reached each page

## Steps

1. **Get the data.** Run `python get_data.py`, or download from the link above and unzip into `data/`.
2. **Understand the shape.** Five files, one per step. `setup_load_funnel` LEFT JOINs them
   into one row per user with a 1/0 flag for each step. Make sure you understand why it's a LEFT JOIN.
3. **Run the analysis.** Run `python db.py` and read `queries.sql`:
   - `funnel_overview`: users at each step and % who move on
   - `biggest_drop`: the leakiest step
   - `funnel_by_device` and `funnel_by_sex`: compare segments
   - `funnel_by_month` and `monthly_by_device`: what changed and where
4. **Open the dashboard.** Run `streamlit run app.py`.
5. **Write it up like a bug report**: what changed, when, on which device, and what to check.

## What you should find

- Only **0.5%** of visitors buy (452 of 90,400).
- Half of visitors never search, and of those who do, only **13.3%** reach payment.
- **Mobile converts 4x better than desktop** (1.0% vs 0.25%), even though there are twice as many desktop visitors.
- Conversion fell from about **0.8% in Jan/Feb to 0.2% in Mar/Apr**. Splitting by device shows two separate problems:
  - On **mobile**, home to search dropped from 80% to 20%
  - On **desktop**, search to payment dropped from 16% to 4%
- Both started in March. That points to a site or app release, not a change in customers.

## Put it on your resume

- Built a 4-step conversion funnel for 90,400 website visitors in SQL and found that mobile converts at 4x the rate of desktop
- Traced a 75% fall in conversion to two device-specific drops starting in March, and flagged them to the product team as likely release bugs

## Interview questions to prepare

- Why LEFT JOIN and not INNER JOIN when building the funnel table?
- Conversion fell. How did you work out *where* it fell?
- What would you ask the engineering team to check first?
- Male and female conversion are nearly the same. Is that worth reporting?

## Make it yours

- Add date and device filters to the dashboard.
- Work out how many purchases were lost: compare Mar/Apr to the Jan/Feb rate.
- Try a real-world version: Google's free GA4 sample of its merchandise store
  (`bigquery-public-data.ga4_obfuscated_sample_ecommerce` in the BigQuery sandbox) has
  full e-commerce events. Build the same funnel there.
- Rebuild the funnel chart in Power BI or Tableau.
