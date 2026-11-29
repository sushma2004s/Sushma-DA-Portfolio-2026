-- Project 10: Airbnb Pricing and Host Analysis
-- Every block starting with "-- name:" is one query.
-- db.py runs the setup_ queries first, then you can run the rest one by one.

-- name: setup_load_listings
-- Load the CSV into a table called listings.
CREATE TABLE listings AS
SELECT *
FROM read_csv('data/AB_NYC_2019.csv');

-- name: first_look
-- Step 1: how big is the data and what does a typical price look like?
-- MEDIAN is safer than AVG here because a few listings cost $10,000 a night.
SELECT
    COUNT(*)                        AS listings,
    COUNT(DISTINCT host_id)         AS hosts,
    COUNT(DISTINCT neighbourhood)   AS neighbourhoods,
    ROUND(AVG(price), 0)            AS avg_price,
    MEDIAN(price)                   AS median_price,
    MIN(price)                      AS min_price,
    MAX(price)                      AS max_price
FROM listings;

-- name: price_outliers
-- Step 2: spot prices that look wrong before you trust any average.
-- $0 is almost certainly bad data. Very high prices skew every average.
SELECT
    SUM(CASE WHEN price = 0 THEN 1 ELSE 0 END)      AS free_listings,
    SUM(CASE WHEN price > 1000 THEN 1 ELSE 0 END)   AS over_1000,
    QUANTILE_CONT(price, 0.99)                      AS price_99th_percentile
FROM listings;

-- name: price_by_borough
-- Step 3: which borough is most expensive? (price 0 removed)
SELECT
    neighbourhood_group                     AS borough,
    COUNT(*)                                AS listings,
    MEDIAN(price)                           AS median_price,
    ROUND(AVG(price), 0)                    AS avg_price,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) AS pct_of_all_listings
FROM listings
WHERE price > 0
GROUP BY neighbourhood_group
ORDER BY median_price DESC;

-- name: price_by_room_type
-- Step 4: how much does room type change the price in each borough?
SELECT
    neighbourhood_group AS borough,
    room_type,
    COUNT(*)            AS listings,
    MEDIAN(price)       AS median_price
FROM listings
WHERE price > 0
GROUP BY neighbourhood_group, room_type
ORDER BY borough, median_price DESC;

-- name: top_neighbourhoods
-- Step 5: the 15 priciest neighbourhoods with at least 50 listings.
-- The HAVING filter stops tiny neighbourhoods with 2 listings topping the list.
SELECT
    neighbourhood,
    neighbourhood_group                             AS borough,
    COUNT(*)                                        AS listings,
    MEDIAN(price)                                   AS median_price,
    RANK() OVER (ORDER BY MEDIAN(price) DESC)       AS price_rank
FROM listings
WHERE price > 0
GROUP BY neighbourhood, neighbourhood_group
HAVING COUNT(*) >= 50
ORDER BY price_rank
LIMIT 15;

-- name: top_hosts
-- Step 6: are a few hosts running lots of listings? (think: hotels or agencies)
SELECT
    host_id,
    ANY_VALUE(host_name)                AS host_name,
    COUNT(*)                            AS listings,
    COUNT(DISTINCT neighbourhood_group) AS boroughs,
    MEDIAN(price)                       AS median_price
FROM listings
GROUP BY host_id
ORDER BY listings DESC
LIMIT 10;

-- name: multi_listing_hosts
-- Step 7: what share of listings belongs to hosts with more than one listing?
SELECT
    CASE WHEN calculated_host_listings_count = 1 THEN 'Single listing host'
         ELSE 'Multi listing host' END                     AS host_type,
    COUNT(*)                                               AS listings,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1)     AS pct_of_listings
FROM listings
GROUP BY host_type;

-- name: popularity_by_price_band
-- Step 8: do cheaper listings get booked (reviewed) more often?
-- reviews_per_month is the best demand signal we have in this dataset.
SELECT
    CASE
        WHEN price < 75   THEN '1. under $75'
        WHEN price < 150  THEN '2. $75-149'
        WHEN price < 300  THEN '3. $150-299'
        ELSE                   '4. $300+'
    END                                        AS price_band,
    COUNT(*)                                   AS listings,
    ROUND(AVG(COALESCE(reviews_per_month, 0)), 2) AS avg_reviews_per_month,
    ROUND(AVG(availability_365), 0)            AS avg_days_available
FROM listings
WHERE price > 0
GROUP BY price_band
ORDER BY price_band;
