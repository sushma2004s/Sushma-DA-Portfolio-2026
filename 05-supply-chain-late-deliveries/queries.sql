-- Project 5: Supply Chain Late Delivery Analysis
-- Every block starting with "-- name:" is one query.
-- The raw file has one row per item in an order (180k rows, about 65k orders).
-- setup_ renames the messy column names, then rolls items up to one row per order.

-- name: setup_1_order_items
CREATE TABLE order_items AS
SELECT
    "Order Id"                                          AS order_id,
    strptime("order date (DateOrders)", '%m/%d/%Y %H:%M') AS order_date,
    "Shipping Mode"                                     AS shipping_mode,
    Market                                              AS market,
    "Order Region"                                      AS region,
    "Customer Segment"                                  AS customer_segment,
    "Category Name"                                     AS category,
    "Department Name"                                   AS department,
    "Delivery Status"                                   AS delivery_status,
    Late_delivery_risk                                  AS is_late,
    "Days for shipping (real)"                          AS days_real,
    "Days for shipment (scheduled)"                     AS days_scheduled,
    Sales                                               AS sales,
    "Order Item Profit Ratio"                           AS profit_ratio,
    "Order Profit Per Order"                            AS item_profit   -- despite the name, this is per item
FROM read_csv('data/DataCoSupplyChainDataset.csv');

-- name: setup_2_orders
-- One row per order. Cancelled orders are removed because they never shipped.
CREATE TABLE orders AS
SELECT
    order_id,
    MIN(order_date)          AS order_date,
    ANY_VALUE(shipping_mode) AS shipping_mode,
    ANY_VALUE(market)        AS market,
    ANY_VALUE(region)        AS region,
    ANY_VALUE(customer_segment) AS customer_segment,
    MAX(is_late)             AS is_late,
    MAX(days_real)           AS days_real,
    MAX(days_scheduled)      AS days_scheduled,
    SUM(sales)               AS sales,
    SUM(item_profit)         AS profit
FROM order_items
WHERE delivery_status <> 'Shipping canceled'
GROUP BY order_id;

-- name: overview
-- Step 1: the headline. How many orders arrive late?
SELECT
    COUNT(*)                                AS orders,
    SUM(is_late)                            AS late_orders,
    ROUND(AVG(is_late) * 100, 1)            AS late_rate_pct,
    ROUND(AVG(days_real), 1)                AS avg_days_to_ship,
    ROUND(AVG(days_scheduled), 1)           AS avg_days_promised,
    ROUND(SUM(sales), 0)                    AS total_sales
FROM orders;

-- name: late_by_shipping_mode
-- Step 2: which shipping option breaks its promise most often?
SELECT
    shipping_mode,
    COUNT(*)                                AS orders,
    ROUND(AVG(is_late) * 100, 1)            AS late_rate_pct,
    ROUND(AVG(days_scheduled), 1)           AS avg_days_promised,
    ROUND(AVG(days_real), 1)                AS avg_days_actual,
    ROUND(AVG(days_real - days_scheduled), 1) AS avg_days_over_promise
FROM orders
GROUP BY shipping_mode
ORDER BY late_rate_pct DESC;

-- name: late_by_market
-- Step 3: is the problem one part of the world, or everywhere?
SELECT
    market,
    COUNT(*)                                AS orders,
    ROUND(AVG(is_late) * 100, 1)            AS late_rate_pct
FROM orders
GROUP BY market
ORDER BY late_rate_pct DESC;

-- name: late_by_region_and_mode
-- Step 4: region x shipping mode. Used for the heatmap in the dashboard.
SELECT
    region,
    shipping_mode,
    COUNT(*)                                AS orders,
    ROUND(AVG(is_late) * 100, 1)            AS late_rate_pct
FROM orders
GROUP BY region, shipping_mode
ORDER BY region, shipping_mode;

-- name: late_by_month
-- Step 5: is it getting better or worse over time?
SELECT
    DATE_TRUNC('month', order_date)         AS month,
    COUNT(*)                                AS orders,
    ROUND(AVG(is_late) * 100, 1)            AS late_rate_pct
FROM orders
GROUP BY month
ORDER BY month;

-- name: late_vs_profit
-- Step 6: do late orders make less money? (profit is per order)
SELECT
    CASE WHEN is_late = 1 THEN 'Late' ELSE 'On time or early' END AS delivery,
    COUNT(*)                                AS orders,
    ROUND(AVG(sales), 2)                    AS avg_sales,
    ROUND(AVG(profit), 2)                   AS avg_profit
FROM orders
GROUP BY delivery;

-- name: what_if_promise
-- Step 7: what if each shipping mode promised one extra day?
-- If late rates collapse, the problem is the promise on the website, not the warehouse.
SELECT
    shipping_mode,
    MAX(days_scheduled)                                           AS days_promised_now,
    ROUND(AVG(is_late) * 100, 1)                                  AS late_rate_now_pct,
    ROUND(AVG(CASE WHEN days_real > days_scheduled + 1 THEN 1 ELSE 0 END) * 100, 1) AS late_rate_with_1_extra_day_pct
FROM orders
GROUP BY shipping_mode
ORDER BY late_rate_now_pct DESC;

-- name: late_by_segment
-- Step 8: are any customer types hit harder? (Consumer, Corporate, Home Office)
SELECT
    customer_segment,
    COUNT(*)                                AS orders,
    ROUND(AVG(is_late) * 100, 1)            AS late_rate_pct,
    ROUND(SUM(sales), 0)                    AS sales
FROM orders
GROUP BY customer_segment
ORDER BY late_rate_pct DESC;
