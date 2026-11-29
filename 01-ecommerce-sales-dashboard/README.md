# 1. E-commerce Sales Dashboard

Join a real company's database tables into a full sales dashboard, and find the one thing that hurts customer reviews most.

**Level:** Intermediate | **Time:** 1-2 weeks | **Skills:** multi-table joins, building a fact table, KPIs, month-over-month growth with LAG, dashboard design

![Dashboard](screenshots/dashboard.png)

## Why this is number 1

This is the closest project to a real analyst job. The data is split across many tables, just like a
company database, and you have to join them correctly before any chart means anything. Then you build
the dashboard a manager would actually open every Monday, and you find an insight they can act on.

## The business question

The head of e-commerce at Olist, a Brazilian online marketplace, wants one dashboard that shows:

- Revenue, orders, average order value and review score
- How revenue is trending month by month
- Which product categories and states bring in the most
- What drives bad reviews

## The data

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) on Kaggle.
About 100,000 orders from 2016 to 2018, across 9 linked files. This project uses 7:

| File | What's in it |
|---|---|
| `olist_orders_dataset.csv` | One row per order: status, purchase and delivery dates |
| `olist_order_items_dataset.csv` | What was in each order: product, price, freight |
| `olist_products_dataset.csv` | Product details, including the category (in Portuguese) |
| `product_category_name_translation.csv` | Category names in English |
| `olist_order_payments_dataset.csv` | How each order was paid |
| `olist_order_reviews_dataset.csv` | 1 to 5 star reviews |
| `olist_customers_dataset.csv` | Customer city and state |

## Steps

1. **Get the data.** Run `python get_data.py`, or download from the link above and unzip into `data/`.
2. **Draw the tables.** On paper, draw the 7 tables and the columns that link them (`order_id`,
   `product_id`, `customer_id`). This 10-minute step saves hours of wrong joins.
3. **Build the fact tables.** Read the two `setup_` queries:
   - `setup_1_item_facts`: one row per item, with an English category name
   - `setup_2_order_facts`: one row per delivered order, with revenue, payment, review and delivery time
4. **Run the analysis.** Run `python db.py` and read `queries.sql`:
   - `kpis`: the numbers for the top of the dashboard
   - `monthly_revenue`: the trend, with month-over-month growth
   - `top_categories` and `revenue_by_state`: where the money comes from
   - `delivery_vs_review` and `review_by_delivery_days`: what hurts reviews
   - `payment_mix`: how people pay
5. **Open the dashboard.** Run `streamlit run app.py`.
6. **Present it.** Practise a 2-minute walkthrough: KPIs, trend, where money comes from, the review insight.

## What you should find

- **13.2M BRL** revenue from **96,203** delivered orders, Jan 2017 to Aug 2018. Average order value is 137 BRL.
- Revenue grew fast through 2017 and peaked in **November 2017 (Black Friday)**, up 52% on October.
- **Health & beauty** and **watches & gifts** are the top categories, each about 9% of revenue.
- **Sao Paulo (SP)** brings in 38% of revenue and gets the fastest delivery (8.7 days on average).
- **Late delivery is the biggest driver of bad reviews:**
  - On-time orders average **4.30 stars**, and 9% get 1 or 2 stars
  - Late orders average **2.57 stars**, and **53%** get 1 or 2 stars
  - Orders delivered within a week average 4.41 stars. Over a month, 2.19.
- 75% of orders are paid by credit card, and 20% by boleto (a Brazilian bank slip).

## Put it on your resume

- Joined 7 tables from a 100k-order e-commerce database into a sales fact table in SQL, and built a KPI dashboard covering revenue, growth, categories, regions and reviews
- Found that late deliveries cut average review scores from 4.3 to 2.6 stars and made bad reviews 6x more likely, and recommended delivery-time targets for the slowest states

## Interview questions to prepare

- Walk me through your data model. Which tables did you join, and on what?
- Why did you build an order-level table before making charts?
- How did you avoid double-counting revenue when one order has many items?
- Why only delivered orders, and only Jan 2017 to Aug 2018?
- Late delivery is linked to bad reviews. What else could explain bad reviews?

## Make it yours

- Add filters for state, category and date range.
- Add a seller view: which sellers have the most late deliveries and worst reviews?
- Use `olist_geolocation_dataset.csv` to map customers.
- Rebuild the whole dashboard in Power BI or Tableau. This is the one to show in interviews.
