# 10. Airbnb Pricing and Host Analysis

Find out what drives Airbnb prices across New York City, and how much of the market a few big hosts control.

**Level:** Beginner | **Time:** 1 weekend | **Skills:** GROUP BY, MEDIAN, percentiles, RANK, outlier checks

![Dashboard](screenshots/dashboard.png)

## The business question

You're an analyst at a short-term rental company planning to enter New York.
Leadership wants to know:

- Which boroughs and neighbourhoods charge the most?
- How much does room type change the price?
- Is the market mostly individuals, or professional hosts with many listings?

## The data

[New York City Airbnb Open Data](https://www.kaggle.com/datasets/dgomonov/new-york-city-airbnb-open-data) on Kaggle.
48,895 listings from 2019, one file: `AB_NYC_2019.csv`.

Useful columns: `neighbourhood_group` (the borough), `neighbourhood`, `room_type`, `price`,
`host_id`, `number_of_reviews`, `reviews_per_month`, `availability_365`.

## Steps

1. **Get the data.** Run `python get_data.py`, or download the zip from the link above and unzip it into `data/`.
2. **Look at it first.** Open the CSV in Excel or Google Sheets. Scroll. Notice the $0 and $10,000 prices.
3. **Run the analysis.** Run `python db.py`, then read `queries.sql` from top to bottom.
   Each query is one step:
   - `first_look`: size of the data and typical price
   - `price_outliers`: spot bad prices before trusting averages
   - `price_by_borough` and `price_by_room_type`: the main comparison
   - `top_neighbourhoods`: the priciest areas (with a minimum of 50 listings)
   - `top_hosts` and `multi_listing_hosts`: who controls supply
   - `popularity_by_price_band`: do cheaper listings get booked more?
4. **Open the dashboard.** Run `streamlit run app.py`.
5. **Write down 3 findings** in your own words. That's your project summary.

## What you should find

- The median listing costs **$106** a night, but the average is **$153**. A few very expensive
  listings (239 over $1,000, max $10,000) pull the average up. This is why you use the median for prices.
- **Manhattan's median is $150**, Brooklyn $90, and the Bronx $65.
- An entire home in Manhattan has a median of **$191**, more than double a private room ($90).
- **Tribeca** is the priciest neighbourhood with 50+ listings, at a $295 median.
- **34% of listings** belong to hosts with more than one listing. The biggest host, Sonder, runs 327.
- Listings under $75 get about 1.2 reviews a month. Listings over $300 get 0.9.

## Put it on your resume

- Analysed 48,895 NYC Airbnb listings with SQL to find price drivers by borough, neighbourhood and room type, and built an interactive Streamlit dashboard
- Found that 34% of supply sits with multi-listing hosts and that Manhattan's median price is 2.3x the Bronx's, and used medians and outlier checks to stop $10,000 listings skewing results

## Interview questions to prepare

- Why did you use the median instead of the average?
- What did you do with the $0 listings, and why?
- Why did you only rank neighbourhoods with 50 or more listings?
- Reviews per month isn't the same as bookings. What would you need to measure demand properly?

## Make it yours

- Add a map of listings using `latitude` and `longitude` (`st.map` or `px.scatter_map`).
- Look for "hidden hotels": hosts with 10+ entire homes available 300+ days a year.
- Download a newer city from [Inside Airbnb](https://insideairbnb.com/get-the-data/) and compare it with 2019.
- Rebuild the dashboard in Power BI or Tableau.
