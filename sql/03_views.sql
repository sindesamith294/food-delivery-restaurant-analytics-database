-- ============================================================================
-- FOOD DELIVERY & RESTAURANT ANALYTICS DATABASE (DBMS PROJECT)
-- File: 03_views.sql
-- Description: Business intelligence and analytical database views 
--              providing simplified access to complex multi-table joins,
--              aggregations, and business metrics.
-- ============================================================================

DROP VIEW IF EXISTS v_top_selling_dishes;
DROP VIEW IF EXISTS v_peak_ordering_hours;
DROP VIEW IF EXISTS v_restaurant_revenue_summary;
DROP VIEW IF EXISTS v_customer_lifetime_value;
DROP VIEW IF EXISTS v_delivery_partner_performance;
DROP VIEW IF EXISTS v_active_orders_tracking;

-- ----------------------------------------------------------------------------
-- VIEW 1: TOP-SELLING DISHES (Aggregate + Multi-table JOIN)
-- Analyzes sales volume, total revenue generated per dish, category, & restaurant
-- ----------------------------------------------------------------------------
CREATE VIEW v_top_selling_dishes AS
SELECT 
    m.item_id,
    m.item_name,
    c.category_name,
    r.name AS restaurant_name,
    r.city,
    m.price AS current_unit_price,
    m.is_veg,
    COUNT(DISTINCT oi.order_id) AS distinct_orders_count,
    SUM(oi.quantity) AS total_units_sold,
    ROUND(SUM(oi.subtotal), 2) AS total_revenue_generated,
    ROUND(AVG(oi.quantity), 1) AS avg_quantity_per_order
FROM menu_items m
INNER JOIN restaurants r ON m.restaurant_id = r.restaurant_id
INNER JOIN menu_categories c ON m.category_id = c.category_id
INNER JOIN order_items oi ON m.item_id = oi.item_id
INNER JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'DELIVERED'
GROUP BY m.item_id, m.item_name, c.category_name, r.name, r.city, m.price, m.is_veg
ORDER BY total_units_sold DESC;

-- ----------------------------------------------------------------------------
-- VIEW 2: PEAK ORDERING HOURS (Date/Time Aggregation)
-- Aggregates orders and revenue across the 24 hours of the day to discover
-- lunch peaks, dinner rushes, and off-peak periods.
-- ----------------------------------------------------------------------------
CREATE VIEW v_peak_ordering_hours AS
SELECT 
    CAST(strftime('%H', order_datetime) AS INTEGER) AS hour_of_day,
    CASE 
        WHEN CAST(strftime('%H', order_datetime) AS INTEGER) BETWEEN 12 AND 14 THEN 'Lunch Rush (12 PM - 3 PM)'
        WHEN CAST(strftime('%H', order_datetime) AS INTEGER) BETWEEN 19 AND 22 THEN 'Dinner Rush (7 PM - 11 PM)'
        WHEN CAST(strftime('%H', order_datetime) AS INTEGER) BETWEEN 15 AND 18 THEN 'Afternoon Snack (3 PM - 7 PM)'
        WHEN CAST(strftime('%H', order_datetime) AS INTEGER) BETWEEN 23 AND 24 OR CAST(strftime('%H', order_datetime) AS INTEGER) BETWEEN 0 AND 3 THEN 'Late Night Craving (11 PM - 4 AM)'
        ELSE 'Morning / Early Lunch (4 AM - 12 PM)'
    END AS time_window_label,
    COUNT(order_id) AS total_orders,
    SUM(CASE WHEN order_status = 'DELIVERED' THEN 1 ELSE 0 END) AS successful_orders,
    SUM(CASE WHEN order_status = 'CANCELLED' THEN 1 ELSE 0 END) AS cancelled_orders,
    ROUND(SUM(net_amount), 2) AS gross_sales,
    ROUND(AVG(net_amount), 2) AS avg_order_value
FROM orders
GROUP BY hour_of_day
ORDER BY total_orders DESC;

-- ----------------------------------------------------------------------------
-- VIEW 3: RESTAURANT REVENUE & PERFORMANCE SCORECARD
-- Comprehensive financial report: Gross Revenue, Platform Commission, 
-- Restaurant Net Payout, Average Order Value (AOV), and Order Fulfilment Rates.
-- ----------------------------------------------------------------------------
CREATE VIEW v_restaurant_revenue_summary AS
SELECT 
    r.restaurant_id,
    r.name AS restaurant_name,
    r.cuisine_type,
    r.city,
    r.commission_rate AS platform_commission_pct,
    COUNT(o.order_id) AS total_orders_placed,
    SUM(CASE WHEN o.order_status = 'DELIVERED' THEN 1 ELSE 0 END) AS delivered_orders,
    SUM(CASE WHEN o.order_status = 'CANCELLED' THEN 1 ELSE 0 END) AS cancelled_orders,
    ROUND(
        (CAST(SUM(CASE WHEN o.order_status = 'CANCELLED' THEN 1 ELSE 0 END) AS REAL) / 
         NULLIF(COUNT(o.order_id), 0)) * 100, 1
    ) AS cancellation_rate_pct,
    ROUND(COALESCE(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN o.total_amount ELSE 0 END), 0), 2) AS gross_food_sales,
    ROUND(COALESCE(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN o.discount_amount ELSE 0 END), 0), 2) AS total_discounts_given,
    ROUND(COALESCE(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN o.net_amount ELSE 0 END), 0), 2) AS net_revenue,
    ROUND(
        COALESCE(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN (o.net_amount * (r.commission_rate / 100.0)) ELSE 0 END), 0), 
        2
    ) AS platform_commission_earned,
    ROUND(
        COALESCE(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN (o.net_amount * (1.0 - (r.commission_rate / 100.0))) ELSE 0 END), 0), 
        2
    ) AS restaurant_net_payout,
    ROUND(
        COALESCE(AVG(CASE WHEN o.order_status = 'DELIVERED' THEN o.net_amount END), 0), 
        2
    ) AS avg_order_value,
    r.rating AS recorded_rating
FROM restaurants r
LEFT JOIN orders o ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.name, r.cuisine_type, r.city, r.commission_rate, r.rating
ORDER BY net_revenue DESC;

-- ----------------------------------------------------------------------------
-- VIEW 4: CUSTOMER LIFETIME VALUE & COHORT TIER
-- Measures customer retention, order frequency, total platform spend, and tier
-- ----------------------------------------------------------------------------
CREATE VIEW v_customer_lifetime_value AS
SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.email,
    c.phone,
    c.city,
    c.loyalty_points,
    COUNT(o.order_id) AS total_orders,
    SUM(CASE WHEN o.order_status = 'DELIVERED' THEN 1 ELSE 0 END) AS completed_orders,
    ROUND(COALESCE(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN o.net_amount ELSE 0 END), 0), 2) AS total_spent,
    ROUND(COALESCE(AVG(CASE WHEN o.order_status = 'DELIVERED' THEN o.net_amount ELSE NULL END), 0), 2) AS avg_spend_per_order,
    MIN(o.order_datetime) AS first_order_date,
    MAX(o.order_datetime) AS most_recent_order_date,
    CASE 
        WHEN COALESCE(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN o.net_amount ELSE 0 END), 0) >= 3000 THEN 'Platinum Member'
        WHEN COALESCE(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN o.net_amount ELSE 0 END), 0) >= 1500 THEN 'Gold Member'
        WHEN COALESCE(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN o.net_amount ELSE 0 END), 0) >= 500  THEN 'Silver Member'
        ELSE 'Bronze / New Member'
    END AS customer_tier
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.email, c.phone, c.city, c.loyalty_points
ORDER BY total_spent DESC;

-- ----------------------------------------------------------------------------
-- VIEW 5: DELIVERY PARTNER PERFORMANCE & EFFICIENCY
-- Measures completed deliveries, turnaround time, distance traveled, and earnings
-- ----------------------------------------------------------------------------
CREATE VIEW v_delivery_partner_performance AS
SELECT 
    dp.partner_id,
    dp.full_name AS partner_name,
    dp.phone,
    dp.vehicle_type,
    dp.rating,
    dp.is_available,
    COUNT(d.delivery_id) AS total_assigned_trips,
    SUM(CASE WHEN d.delivery_status = 'DELIVERED' THEN 1 ELSE 0 END) AS completed_deliveries,
    ROUND(COALESCE(SUM(d.distance_km), 0), 1) AS total_distance_km,
    ROUND(COALESCE(AVG(d.distance_km), 0), 2) AS avg_trip_distance_km,
    ROUND(
        AVG(CASE 
            WHEN d.delivery_status = 'DELIVERED' AND d.delivered_time IS NOT NULL AND d.pickup_time IS NOT NULL 
            THEN (strftime('%s', d.delivered_time) - strftime('%s', d.pickup_time)) / 60.0 
            ELSE NULL 
        END), 
        1
    ) AS avg_transit_duration_minutes,
    ROUND(COALESCE(SUM(d.partner_payout), 0), 2) AS total_payout_earned
FROM delivery_partners dp
LEFT JOIN deliveries d ON dp.partner_id = d.partner_id
GROUP BY dp.partner_id, dp.full_name, dp.phone, dp.vehicle_type, dp.rating, dp.is_available
ORDER BY completed_deliveries DESC;

-- ----------------------------------------------------------------------------
-- VIEW 6: REAL-TIME ACTIVE ORDERS TRACKING
-- For live operations: Monitors orders currently in pipeline (Placed to Out for delivery)
-- ----------------------------------------------------------------------------
CREATE VIEW v_active_orders_tracking AS
SELECT 
    o.order_id,
    o.order_datetime,
    o.order_status,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.phone AS customer_phone,
    r.name AS restaurant_name,
    r.phone AS restaurant_phone,
    o.net_amount,
    p.payment_method,
    p.payment_status,
    dp.full_name AS delivery_partner_name,
    dp.phone AS partner_phone,
    d.delivery_status,
    ROUND((strftime('%s', 'now') - strftime('%s', o.order_datetime)) / 60.0, 0) AS elapsed_minutes
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN restaurants r ON o.restaurant_id = r.restaurant_id
LEFT JOIN payments p ON o.order_id = p.order_id
LEFT JOIN deliveries d ON o.order_id = d.order_id
LEFT JOIN delivery_partners dp ON d.partner_id = dp.partner_id
WHERE o.order_status IN ('PLACED', 'CONFIRMED', 'PREPARING', 'OUT_FOR_DELIVERY')
ORDER BY o.order_datetime DESC;
