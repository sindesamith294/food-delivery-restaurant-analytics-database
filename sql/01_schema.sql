-- ============================================================================
-- FOOD DELIVERY & RESTAURANT ANALYTICS DATABASE (DBMS PROJECT)
-- File: 01_schema.sql
-- Description: DDL Schema definition with Primary Keys, Foreign Keys, 
--              Check Constraints, Unique Constraints, and Default Values.
-- ============================================================================

-- Disable foreign keys temporarily during drop if exists
PRAGMA foreign_keys = OFF;

DROP TABLE IF EXISTS reviews;
DROP TABLE IF EXISTS deliveries;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS menu_items;
DROP TABLE IF EXISTS menu_categories;
DROP TABLE IF EXISTS delivery_partners;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS restaurants;

PRAGMA foreign_keys = ON;

-- ----------------------------------------------------------------------------
-- 1. RESTAURANTS
-- Stores restaurant profiles, operational status, commission rates, and ratings
-- ----------------------------------------------------------------------------
CREATE TABLE restaurants (
    restaurant_id       INTEGER PRIMARY KEY AUTOINCREMENT,
    name                VARCHAR(100) NOT NULL,
    cuisine_type        VARCHAR(50) NOT NULL,
    address             VARCHAR(255) NOT NULL,
    city                VARCHAR(50) NOT NULL,
    phone               VARCHAR(20) NOT NULL UNIQUE,
    email               VARCHAR(100) UNIQUE,
    rating              DECIMAL(3, 2) DEFAULT 4.00 CHECK (rating >= 1.00 AND rating <= 5.00),
    commission_rate     DECIMAL(4, 2) DEFAULT 15.00 CHECK (commission_rate >= 0.00 AND commission_rate <= 40.00), -- Platform fee %
    is_active           BOOLEAN DEFAULT 1 CHECK (is_active IN (0, 1)),
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ----------------------------------------------------------------------------
-- 2. MENU CATEGORIES
-- Categories per restaurant (e.g., Starters, Main Course, Biryani, Desserts)
-- ----------------------------------------------------------------------------
CREATE TABLE menu_categories (
    category_id         INTEGER PRIMARY KEY AUTOINCREMENT,
    restaurant_id       INTEGER NOT NULL,
    category_name       VARCHAR(60) NOT NULL,
    description         TEXT,
    FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id) ON DELETE CASCADE,
    CONSTRAINT uq_restaurant_category UNIQUE (restaurant_id, category_name)
);

-- ----------------------------------------------------------------------------
-- 3. MENU ITEMS
-- Food dishes offered by restaurants with pricing, veg flag, and availability
-- ----------------------------------------------------------------------------
CREATE TABLE menu_items (
    item_id             INTEGER PRIMARY KEY AUTOINCREMENT,
    restaurant_id       INTEGER NOT NULL,
    category_id         INTEGER NOT NULL,
    item_name           VARCHAR(100) NOT NULL,
    description         TEXT,
    price               DECIMAL(8, 2) NOT NULL CHECK (price > 0),
    is_veg              BOOLEAN DEFAULT 1 CHECK (is_veg IN (0, 1)),
    is_available        BOOLEAN DEFAULT 1 CHECK (is_available IN (0, 1)),
    prep_time_minutes   INTEGER DEFAULT 20 CHECK (prep_time_minutes > 0),
    FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES menu_categories(category_id) ON DELETE RESTRICT
);

-- ----------------------------------------------------------------------------
-- 4. CUSTOMERS
-- Registered users placing orders, earning loyalty points, with contact details
-- ----------------------------------------------------------------------------
CREATE TABLE customers (
    customer_id         INTEGER PRIMARY KEY AUTOINCREMENT,
    first_name          VARCHAR(50) NOT NULL,
    last_name           VARCHAR(50) NOT NULL,
    email               VARCHAR(100) NOT NULL UNIQUE,
    phone               VARCHAR(20) NOT NULL UNIQUE,
    address             VARCHAR(255) NOT NULL,
    city                VARCHAR(50) NOT NULL,
    loyalty_points      INTEGER DEFAULT 0 CHECK (loyalty_points >= 0),
    joined_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ----------------------------------------------------------------------------
-- 5. DELIVERY PARTNERS (Riders/Drivers)
-- Personnel fulfilling customer orders with vehicle info and status
-- ----------------------------------------------------------------------------
CREATE TABLE delivery_partners (
    partner_id          INTEGER PRIMARY KEY AUTOINCREMENT,
    full_name           VARCHAR(100) NOT NULL,
    phone               VARCHAR(20) NOT NULL UNIQUE,
    vehicle_type        VARCHAR(30) NOT NULL CHECK (vehicle_type IN ('Bike', 'Scooter', 'EV', 'Bicycle')),
    rating              DECIMAL(3, 2) DEFAULT 5.00 CHECK (rating >= 1.00 AND rating <= 5.00),
    is_available        BOOLEAN DEFAULT 1 CHECK (is_available IN (0, 1)),
    total_deliveries    INTEGER DEFAULT 0 CHECK (total_deliveries >= 0),
    joined_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ----------------------------------------------------------------------------
-- 6. ORDERS
-- Customer orders linking customer, restaurant, delivery address & total amounts
-- ----------------------------------------------------------------------------
CREATE TABLE orders (
    order_id            INTEGER PRIMARY KEY AUTOINCREMENT,
    customer_id         INTEGER NOT NULL,
    restaurant_id       INTEGER NOT NULL,
    order_status        VARCHAR(30) DEFAULT 'PLACED' 
                        CHECK (order_status IN ('PLACED', 'CONFIRMED', 'PREPARING', 'OUT_FOR_DELIVERY', 'DELIVERED', 'CANCELLED')),
    order_datetime      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total_amount        DECIMAL(10, 2) NOT NULL DEFAULT 0.00 CHECK (total_amount >= 0.00),
    discount_amount     DECIMAL(10, 2) DEFAULT 0.00 CHECK (discount_amount >= 0.00),
    delivery_fee        DECIMAL(6, 2) DEFAULT 40.00 CHECK (delivery_fee >= 0.00),
    net_amount          DECIMAL(10, 2) NOT NULL DEFAULT 0.00 CHECK (net_amount >= 0.00),
    delivery_address    VARCHAR(255) NOT NULL,
    special_notes       TEXT,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE RESTRICT,
    FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id) ON DELETE RESTRICT
);

-- ----------------------------------------------------------------------------
-- 7. ORDER ITEMS
-- Associative table (bridge) resolving N:M between orders and menu_items
-- ----------------------------------------------------------------------------
CREATE TABLE order_items (
    order_item_id       INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id            INTEGER NOT NULL,
    item_id             INTEGER NOT NULL,
    quantity            INTEGER NOT NULL CHECK (quantity > 0),
    unit_price          DECIMAL(8, 2) NOT NULL CHECK (unit_price > 0),
    subtotal            DECIMAL(10, 2) NOT NULL CHECK (subtotal > 0),
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (item_id) REFERENCES menu_items(item_id) ON DELETE RESTRICT,
    CONSTRAINT uq_order_item UNIQUE (order_id, item_id)
);

-- ----------------------------------------------------------------------------
-- 8. PAYMENTS
-- Transactions recorded per order with payment methods and gateway status
-- ----------------------------------------------------------------------------
CREATE TABLE payments (
    payment_id          INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id            INTEGER NOT NULL UNIQUE,
    payment_method      VARCHAR(30) NOT NULL 
                        CHECK (payment_method IN ('UPI', 'CREDIT_CARD', 'DEBIT_CARD', 'CASH_ON_DELIVERY', 'WALLET', 'NET_BANKING')),
    payment_status      VARCHAR(20) DEFAULT 'SUCCESS' 
                        CHECK (payment_status IN ('PENDING', 'SUCCESS', 'FAILED', 'REFUNDED')),
    transaction_ref     VARCHAR(64) UNIQUE,
    amount              DECIMAL(10, 2) NOT NULL CHECK (amount >= 0),
    paid_at             TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE
);

-- ----------------------------------------------------------------------------
-- 9. DELIVERIES
-- Logistics assignment tracking pickup, transit, and delivery time & payouts
-- ----------------------------------------------------------------------------
CREATE TABLE deliveries (
    delivery_id         INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id            INTEGER NOT NULL UNIQUE,
    partner_id          INTEGER NOT NULL,
    pickup_time         TIMESTAMP,
    delivered_time      TIMESTAMP,
    delivery_status     VARCHAR(30) DEFAULT 'ASSIGNED' 
                        CHECK (delivery_status IN ('ASSIGNED', 'PICKED_UP', 'IN_TRANSIT', 'DELIVERED', 'FAILED')),
    distance_km         DECIMAL(5, 2) CHECK (distance_km > 0),
    partner_payout      DECIMAL(6, 2) CHECK (partner_payout >= 0),
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (partner_id) REFERENCES delivery_partners(partner_id) ON DELETE RESTRICT
);

-- ----------------------------------------------------------------------------
-- 10. REVIEWS
-- Customer feedback on food and delivery experience
-- ----------------------------------------------------------------------------
CREATE TABLE reviews (
    review_id           INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id            INTEGER NOT NULL UNIQUE,
    customer_id         INTEGER NOT NULL,
    restaurant_id       INTEGER NOT NULL,
    restaurant_rating   INTEGER NOT NULL CHECK (restaurant_rating BETWEEN 1 AND 5),
    delivery_rating     INTEGER CHECK (delivery_rating BETWEEN 1 AND 5),
    review_text         TEXT,
    review_date         TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE CASCADE,
    FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id) ON DELETE CASCADE
);
