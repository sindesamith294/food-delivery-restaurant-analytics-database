-- ============================================================================
-- FOOD DELIVERY & RESTAURANT ANALYTICS DATABASE (DBMS PROJECT)
-- File: 02_indexes.sql
-- Description: Indexes for B-Tree lookup, Foreign Key join acceleration,
--              and optimization of analytics queries (top dishes, peak hours, revenue).
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. FOREIGN KEY COVERING INDEXES
-- Databases do not always auto-index foreign keys. Explicit indexes eliminate
-- full table scans during JOIN operations and cascading foreign key checks.
-- ----------------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_menu_categories_rest 
    ON menu_categories(restaurant_id);

CREATE INDEX IF NOT EXISTS idx_menu_items_rest 
    ON menu_items(restaurant_id);

CREATE INDEX IF NOT EXISTS idx_menu_items_cat 
    ON menu_items(category_id);

CREATE INDEX IF NOT EXISTS idx_orders_customer 
    ON orders(customer_id);

CREATE INDEX IF NOT EXISTS idx_orders_restaurant 
    ON orders(restaurant_id);

CREATE INDEX IF NOT EXISTS idx_order_items_order 
    ON order_items(order_id);

CREATE INDEX IF NOT EXISTS idx_order_items_item 
    ON order_items(item_id);

CREATE INDEX IF NOT EXISTS idx_deliveries_partner 
    ON deliveries(partner_id);

CREATE INDEX IF NOT EXISTS idx_reviews_restaurant 
    ON reviews(restaurant_id);

-- ----------------------------------------------------------------------------
-- 2. ANALYTICS OPTIMIZATION INDEXES
-- ----------------------------------------------------------------------------

-- A. Peak Ordering Hours & Time Trend Analysis:
-- Enables rapid range scans and date/time extractions without full table scans.
CREATE INDEX IF NOT EXISTS idx_orders_datetime 
    ON orders(order_datetime);

-- B. Composite Index for Restaurant Revenue & Sales Reporting:
-- Satisfies queries filtering by restaurant and delivered status while summing revenue.
CREATE INDEX IF NOT EXISTS idx_orders_rest_status_net 
    ON orders(restaurant_id, order_status, net_amount);

-- C. Composite Index for Menu Item Filtering & Price Ordering:
-- Accelerates customer menu browsing (filter available items by restaurant).
CREATE INDEX IF NOT EXISTS idx_menu_items_rest_avail_price 
    ON menu_items(restaurant_id, is_available, price);

-- D. Composite Index for Order Items Aggregation (Top-Selling Dishes):
-- Allows fast aggregation of sales volume and revenue by dish.
CREATE INDEX IF NOT EXISTS idx_order_items_item_qty_subtotal 
    ON order_items(item_id, quantity, subtotal);

-- E. Delivery Performance Tracking:
-- Optimizes queries measuring partner delivery times and statuses.
CREATE INDEX IF NOT EXISTS idx_deliveries_status_times 
    ON deliveries(delivery_status, pickup_time, delivered_time);

-- F. Customer Activity and Order Frequency:
-- Accelerates customer order history and Recency-Frequency-Monetary (RFM) queries.
CREATE INDEX IF NOT EXISTS idx_orders_cust_datetime 
    ON orders(customer_id, order_datetime);
