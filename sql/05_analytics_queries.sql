-- ============================================================================
-- FOOD DELIVERY & RESTAURANT ANALYTICS DATABASE (DBMS PROJECT)
-- File: 05_analytics_queries.sql
-- Description: Comprehensive suite of analytical queries demonstrating
--              INNER/LEFT/SELF JOINs, Aggregate functions (SUM, AVG, COUNT, MIN, MAX),
--              Window Functions (RANK, DENSE_RANK, PARTITION BY), Subqueries,
--              HAVING clauses, and EXPLAIN QUERY PLAN optimizations.
-- ============================================================================

-- ============================================================================
-- SECTION 1: TOP-SELLING DISHES (Sales Volume & Revenue)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Query 1.1: Top 10 Best-Selling Dishes Overall (Joins + Aggregates)
-- Concept: Joins order_items, menu_items, restaurants, orders.
-- Filters for DELIVERED orders, aggregates volume and revenue.
-- ----------------------------------------------------------------------------
SELECT 
    m.item_id,
    m.item_name,
    r.name AS restaurant_name,
    r.city,
    m.price AS unit_price,
    CASE WHEN m.is_veg = 1 THEN 'Veg' ELSE 'Non-Veg' END AS food_type,
    COUNT(DISTINCT oi.order_id) AS total_orders_featured,
    SUM(oi.quantity) AS total_units_sold,
    ROUND(SUM(oi.subtotal), 2) AS total_revenue
FROM order_items oi
INNER JOIN menu_items m ON oi.item_id = m.item_id
INNER JOIN restaurants r ON m.restaurant_id = r.restaurant_id
INNER JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'DELIVERED'
GROUP BY m.item_id, m.item_name, r.name, r.city, m.price, m.is_veg
ORDER BY total_units_sold DESC, total_revenue DESC
LIMIT 10;

-- ----------------------------------------------------------------------------
-- Query 1.2: Top-Selling Dish Per Restaurant (Window Function: DENSE_RANK)
-- Concept: Computes the #1 dish within each restaurant using PARTITION BY
-- ----------------------------------------------------------------------------
WITH RankedDishes AS (
    SELECT 
        r.name AS restaurant_name,
        m.item_name,
        m.price,
        SUM(oi.quantity) AS units_sold,
        ROUND(SUM(oi.subtotal), 2) AS dish_revenue,
        DENSE_RANK() OVER (
            PARTITION BY r.restaurant_id 
            ORDER BY SUM(oi.quantity) DESC, SUM(oi.subtotal) DESC
        ) as sales_rank
    FROM order_items oi
    INNER JOIN menu_items m ON oi.item_id = m.item_id
    INNER JOIN restaurants r ON m.restaurant_id = r.restaurant_id
    INNER JOIN orders o ON oi.order_id = o.order_id
    WHERE o.order_status = 'DELIVERED'
    GROUP BY r.restaurant_id, r.name, m.item_id, m.item_name, m.price
)
SELECT 
    restaurant_name,
    item_name AS top_signature_dish,
    price,
    units_sold,
    dish_revenue
FROM RankedDishes
WHERE sales_rank = 1
ORDER BY units_sold DESC;

-- ----------------------------------------------------------------------------
-- Query 1.3: Top Veg vs Non-Veg Dishes Comparison (Aggregate + GROUP BY)
-- Concept: Business comparative breakdown of dietary demand and revenue
-- ----------------------------------------------------------------------------
SELECT 
    CASE WHEN m.is_veg = 1 THEN 'Vegetarian' ELSE 'Non-Vegetarian' END AS diet_category,
    COUNT(DISTINCT m.item_id) AS distinct_items_sold,
    SUM(oi.quantity) AS total_quantity_sold,
    ROUND(SUM(oi.subtotal), 2) AS total_revenue,
    ROUND(AVG(oi.unit_price), 2) AS avg_item_price,
    ROUND(
        (SUM(oi.subtotal) * 100.0 / (SELECT SUM(subtotal) FROM order_items oi2 
                                     JOIN orders o2 ON oi2.order_id = o2.order_id 
                                     WHERE o2.order_status = 'DELIVERED')), 1
    ) AS revenue_share_pct
FROM order_items oi
INNER JOIN menu_items m ON oi.item_id = m.item_id
INNER JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'DELIVERED'
GROUP BY m.is_veg;

-- ----------------------------------------------------------------------------
-- Query 1.4: Frequently Bought Together (Self-Join / Market Basket Analysis)
-- Concept: Finds pairs of menu items most commonly co-ordered in the same order
-- ----------------------------------------------------------------------------
SELECT 
    m1.item_name AS item_a,
    m2.item_name AS item_b,
    COUNT(*) AS times_ordered_together
FROM order_items oi1
INNER JOIN order_items oi2 
    ON oi1.order_id = oi2.order_id 
    AND oi1.item_id < oi2.item_id -- Prevents duplicate reverse pairs and self-matching
INNER JOIN menu_items m1 ON oi1.item_id = m1.item_id
INNER JOIN menu_items m2 ON oi2.item_id = m2.item_id
GROUP BY m1.item_name, m2.item_name
HAVING COUNT(*) >= 2
ORDER BY times_ordered_together DESC
LIMIT 10;


-- ============================================================================
-- SECTION 2: PEAK ORDERING HOURS & TEMPORAL PATTERNS
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Query 2.1: 24-Hour Order Volume & Revenue Distribution (Date/Time Functions)
-- Concept: Extracts the hour using strftime, computes volume, revenue, and AOV
-- ----------------------------------------------------------------------------
SELECT 
    CAST(strftime('%H', order_datetime) AS INTEGER) AS hour_24,
    PRINTF('%02d:00 - %02d:59', CAST(strftime('%H', order_datetime) AS INTEGER), CAST(strftime('%H', order_datetime) AS INTEGER)) AS time_slot,
    COUNT(order_id) AS order_count,
    ROUND(SUM(net_amount), 2) AS gross_sales,
    ROUND(AVG(net_amount), 2) AS avg_ticket_size,
    ROUND(
        COUNT(order_id) * 100.0 / (SELECT COUNT(*) FROM orders), 1
    ) AS pct_of_total_daily_orders
FROM orders
GROUP BY hour_24
ORDER BY order_count DESC;

-- ----------------------------------------------------------------------------
-- Query 2.2: Meal Period Performance (Lunch vs Dinner vs Late Night)
-- Concept: CASE statement classification into operational shifts with aggregation
-- ----------------------------------------------------------------------------
SELECT 
    CASE 
        WHEN CAST(strftime('%H', order_datetime) AS INTEGER) BETWEEN 12 AND 14 THEN '1. Lunch Rush (12 PM - 3 PM)'
        WHEN CAST(strftime('%H', order_datetime) AS INTEGER) BETWEEN 15 AND 18 THEN '2. Afternoon Snack (3 PM - 7 PM)'
        WHEN CAST(strftime('%H', order_datetime) AS INTEGER) BETWEEN 19 AND 22 THEN '3. Dinner Peak (7 PM - 11 PM)'
        WHEN CAST(strftime('%H', order_datetime) AS INTEGER) >= 23 OR CAST(strftime('%H', order_datetime) AS INTEGER) <= 3 THEN '4. Late Night (11 PM - 4 AM)'
        ELSE '5. Breakfast / Off-Hours (4 AM - 12 PM)'
    END AS service_window,
    COUNT(order_id) AS orders_handled,
    ROUND(SUM(net_amount), 2) AS total_sales,
    ROUND(AVG(net_amount), 2) AS avg_spend_per_order,
    ROUND(
        SUM(net_amount) * 100.0 / (SELECT SUM(net_amount) FROM orders WHERE order_status = 'DELIVERED'), 1
    ) AS sales_contribution_pct
FROM orders
WHERE order_status = 'DELIVERED'
GROUP BY service_window
ORDER BY total_sales DESC;

-- ----------------------------------------------------------------------------
-- Query 2.3: Peak Ordering Hour per Cuisine Type
-- Concept: Subquery / CTE with window ranking to find the busiest hour per cuisine
-- ----------------------------------------------------------------------------
WITH CuisineHourlyOrders AS (
    SELECT 
        r.cuisine_type,
        CAST(strftime('%H', o.order_datetime) AS INTEGER) AS order_hour,
        COUNT(o.order_id) AS order_count,
        ROUND(SUM(o.net_amount), 2) AS hour_revenue,
        DENSE_RANK() OVER (
            PARTITION BY r.cuisine_type 
            ORDER BY COUNT(o.order_id) DESC
        ) AS rank_in_cuisine
    FROM orders o
    INNER JOIN restaurants r ON o.restaurant_id = r.restaurant_id
    GROUP BY r.cuisine_type, order_hour
)
SELECT 
    cuisine_type,
    PRINTF('%02d:00 hrs', order_hour) AS peak_traffic_hour,
    order_count AS orders_in_peak_hour,
    hour_revenue AS revenue_in_peak_hour
FROM CuisineHourlyOrders
WHERE rank_in_cuisine = 1
ORDER BY orders_in_peak_hour DESC;


-- ============================================================================
-- SECTION 3: RESTAURANT REVENUE & FINANCIAL REPORTING
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Query 3.1: Full Financial P&L Breakdown per Restaurant (Joins + Aggregates)
-- Concept: Gross food sales, discounts funded, net sales, platform commission,
-- and net restaurant payout.
-- ----------------------------------------------------------------------------
SELECT 
    r.restaurant_id,
    r.name AS restaurant_name,
    r.city,
    r.commission_rate AS comm_pct,
    COUNT(o.order_id) AS total_orders,
    SUM(CASE WHEN o.order_status = 'DELIVERED' THEN 1 ELSE 0 END) AS fulfilled_orders,
    ROUND(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN o.total_amount ELSE 0 END), 2) AS gross_sales,
    ROUND(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN o.discount_amount ELSE 0 END), 2) AS discounts_given,
    ROUND(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN o.net_amount ELSE 0 END), 2) AS net_revenue,
    ROUND(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN o.net_amount * (r.commission_rate / 100.0) ELSE 0 END), 2) AS platform_commission,
    ROUND(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN o.net_amount * (1.0 - (r.commission_rate / 100.0)) ELSE 0 END), 2) AS restaurant_net_earnings,
    ROUND(AVG(CASE WHEN o.order_status = 'DELIVERED' THEN o.net_amount ELSE NULL END), 2) AS avg_order_value
FROM restaurants r
LEFT JOIN orders o ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.name, r.city, r.commission_rate
ORDER BY net_revenue DESC;

-- ----------------------------------------------------------------------------
-- Query 3.2: High-Performing Restaurants Above City Average (Subquery + HAVING)
-- Concept: Identifies restaurants generating higher revenue than their city's average
-- ----------------------------------------------------------------------------
SELECT 
    r.city,
    r.name AS restaurant_name,
    r.cuisine_type,
    ROUND(SUM(o.net_amount), 2) AS restaurant_net_sales
FROM restaurants r
INNER JOIN orders o ON r.restaurant_id = o.restaurant_id
WHERE o.order_status = 'DELIVERED'
GROUP BY r.restaurant_id, r.city, r.name, r.cuisine_type
HAVING SUM(o.net_amount) > (
    -- Correlated subquery computing average restaurant revenue in the same city
    SELECT AVG(city_rest_sales)
    FROM (
        SELECT SUM(o2.net_amount) AS city_rest_sales
        FROM restaurants r2
        INNER JOIN orders o2 ON r2.restaurant_id = o2.restaurant_id
        WHERE o2.order_status = 'DELIVERED' AND r2.city = r.city
        GROUP BY r2.restaurant_id
    )
)
ORDER BY r.city, restaurant_net_sales DESC;

-- ----------------------------------------------------------------------------
-- Query 3.3: Lost Revenue Analysis from Order Cancellations
-- Concept: Measures operational leakage caused by cancelled orders
-- ----------------------------------------------------------------------------
SELECT 
    r.name AS restaurant_name,
    COUNT(CASE WHEN o.order_status = 'CANCELLED' THEN 1 END) AS cancelled_orders_count,
    ROUND(SUM(CASE WHEN o.order_status = 'CANCELLED' THEN o.net_amount ELSE 0 END), 2) AS lost_potential_revenue,
    ROUND(
        COUNT(CASE WHEN o.order_status = 'CANCELLED' THEN 1 END) * 100.0 / NULLIF(COUNT(o.order_id), 0), 1
    ) AS cancellation_rate_pct
FROM restaurants r
INNER JOIN orders o ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.name
HAVING COUNT(CASE WHEN o.order_status = 'CANCELLED' THEN 1 END) > 0
ORDER BY lost_potential_revenue DESC;


-- ============================================================================
-- SECTION 4: CUSTOMER, LOGISTICS & PAYMENT ANALYTICS
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Query 4.1: Customer RFM Segmentation (Recency, Frequency, Monetary)
-- Concept: Multi-table JOIN and Window ranking to classify VIP customers
-- ----------------------------------------------------------------------------
SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.city,
    COUNT(o.order_id) AS order_frequency,
    ROUND(SUM(o.net_amount), 2) AS total_monetary_spend,
    ROUND(AVG(o.net_amount), 2) AS avg_monetary_spend,
    MAX(o.order_datetime) AS most_recent_order,
    CASE 
        WHEN SUM(o.net_amount) >= 3000 THEN 'Tier 1 - VIP Platinum'
        WHEN SUM(o.net_amount) >= 1500 THEN 'Tier 2 - Loyal Gold'
        WHEN SUM(o.net_amount) >= 700  THEN 'Tier 3 - Regular Silver'
        ELSE 'Tier 4 - Standard'
    END AS customer_segment
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'DELIVERED'
GROUP BY c.customer_id, customer_name, c.city
ORDER BY total_monetary_spend DESC;

-- ----------------------------------------------------------------------------
-- Query 4.2: Delivery Fleet Efficiency & SLA Compliance (Transit Duration)
-- Concept: Join deliveries and delivery_partners; compute epoch time differences
-- ----------------------------------------------------------------------------
SELECT 
    dp.partner_id,
    dp.full_name AS partner_name,
    dp.vehicle_type,
    dp.rating,
    COUNT(d.delivery_id) AS trips_completed,
    ROUND(AVG(d.distance_km), 2) AS avg_trip_distance_km,
    ROUND(
        AVG(
            (strftime('%s', d.delivered_time) - strftime('%s', d.pickup_time)) / 60.0
        ), 1
    ) AS avg_delivery_minutes,
    ROUND(SUM(d.partner_payout), 2) AS total_payouts
FROM delivery_partners dp
INNER JOIN deliveries d ON dp.partner_id = d.partner_id
WHERE d.delivery_status = 'DELIVERED' 
  AND d.delivered_time IS NOT NULL 
  AND d.pickup_time IS NOT NULL
GROUP BY dp.partner_id, dp.full_name, dp.vehicle_type, dp.rating
ORDER BY trips_completed DESC, avg_delivery_minutes ASC;

-- ----------------------------------------------------------------------------
-- Query 4.3: Payment Method Market Share & Failure Rate Analysis
-- Concept: Aggregation over payments table showing volume and success rates
-- ----------------------------------------------------------------------------
SELECT 
    payment_method,
    COUNT(payment_id) AS transactions_attempted,
    SUM(CASE WHEN payment_status = 'SUCCESS' THEN 1 ELSE 0 END) AS successful_txns,
    SUM(CASE WHEN payment_status = 'REFUNDED' THEN 1 ELSE 0 END) AS refunded_txns,
    ROUND(SUM(CASE WHEN payment_status = 'SUCCESS' THEN amount ELSE 0 END), 2) AS total_processed_volume,
    ROUND(
        SUM(CASE WHEN payment_status = 'SUCCESS' THEN 1 ELSE 0 END) * 100.0 / COUNT(payment_id), 1
    ) AS success_rate_pct
FROM payments
GROUP BY payment_method
ORDER BY total_processed_volume DESC;

-- ----------------------------------------------------------------------------
-- Query 4.4: Complete End-to-End Order Journey (5-Table INNER/LEFT JOIN)
-- Concept: Demonstrates connecting Customer -> Order -> Restaurant -> Delivery -> Partner -> Payment
-- ----------------------------------------------------------------------------
SELECT 
    o.order_id,
    o.order_datetime,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.phone AS customer_phone,
    r.name AS restaurant_name,
    o.net_amount AS bill_amount,
    p.payment_method,
    p.payment_status,
    COALESCE(dp.full_name, 'Unassigned') AS delivery_partner,
    d.delivery_status,
    d.distance_km,
    ROUND(
        (strftime('%s', d.delivered_time) - strftime('%s', d.pickup_time)) / 60.0, 1
    ) AS transit_mins
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN restaurants r ON o.restaurant_id = r.restaurant_id
LEFT JOIN payments p ON o.order_id = p.order_id
LEFT JOIN deliveries d ON o.order_id = d.order_id
LEFT JOIN delivery_partners dp ON d.partner_id = dp.partner_id
ORDER BY o.order_datetime DESC
LIMIT 15;


-- ============================================================================
-- SECTION 5: INDEX PERFORMANCE EVALUATION (EXPLAIN QUERY PLAN)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Query 5.1: EXPLAIN Plan for Peak Ordering Hour Scan
-- Validates that orders table uses idx_orders_datetime instead of full table scan
-- ----------------------------------------------------------------------------
EXPLAIN QUERY PLAN
SELECT 
    CAST(strftime('%H', order_datetime) AS INTEGER) AS hour_24,
    COUNT(order_id) AS order_count,
    ROUND(SUM(net_amount), 2) AS gross_sales
FROM orders
WHERE order_datetime >= '2026-03-01 00:00:00'
GROUP BY hour_24;

-- ----------------------------------------------------------------------------
-- Query 5.2: EXPLAIN Plan for Restaurant Delivered Orders & Revenue Scan
-- Validates usage of composite index idx_orders_rest_status_net
-- ----------------------------------------------------------------------------
EXPLAIN QUERY PLAN
SELECT 
    restaurant_id, 
    COUNT(order_id) AS total_delivered,
    SUM(net_amount) AS revenue
FROM orders
WHERE order_status = 'DELIVERED'
GROUP BY restaurant_id;
