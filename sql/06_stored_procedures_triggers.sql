-- ============================================================================
-- FOOD DELIVERY & RESTAURANT ANALYTICS DATABASE (DBMS PROJECT)
-- File: 06_stored_procedures_triggers.sql
-- Description: Business rules, audit logs, and automated event triggers
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. AUDIT LOG TABLE: ORDER STATUS HISTORY
-- Tracks every state transition of an order with timestamp and user/system notes
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS order_status_audit (
    audit_id        INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id        INTEGER NOT NULL,
    old_status      VARCHAR(30),
    new_status      VARCHAR(30) NOT NULL,
    changed_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE
);

-- ----------------------------------------------------------------------------
-- 2. TRIGGER: AUDIT ORDER STATUS CHANGES
-- Fires whenever order_status in orders table is modified
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_audit_order_status_update;
CREATE TRIGGER trg_audit_order_status_update
AFTER UPDATE OF order_status ON orders
FOR EACH ROW
WHEN OLD.order_status <> NEW.order_status
BEGIN
    INSERT INTO order_status_audit (order_id, old_status, new_status, changed_at)
    VALUES (NEW.order_id, OLD.order_status, NEW.order_status, CURRENT_TIMESTAMP);
END;

-- ----------------------------------------------------------------------------
-- 3. TRIGGER: AUTOMATE DELIVERY PARTNER COMPLETED COUNT & LOYALTY POINTS
-- When a delivery status changes to DELIVERED:
--  a) Increment total_deliveries on the delivery_partner
--  b) Credit loyalty points to customer (1 point per 10 currency units spent)
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_on_delivery_completed;
CREATE TRIGGER trg_on_delivery_completed
AFTER UPDATE OF delivery_status ON deliveries
FOR EACH ROW
WHEN NEW.delivery_status = 'DELIVERED' AND OLD.delivery_status <> 'DELIVERED'
BEGIN
    -- Increment rider delivery count
    UPDATE delivery_partners
    SET total_deliveries = total_deliveries + 1
    WHERE partner_id = NEW.partner_id;

    -- Award loyalty points to the customer for this order
    UPDATE customers
    SET loyalty_points = loyalty_points + CAST(
        (SELECT (net_amount / 10.0) FROM orders WHERE order_id = NEW.order_id) AS INTEGER
    )
    WHERE customer_id = (SELECT customer_id FROM orders WHERE order_id = NEW.order_id);
END;

-- ----------------------------------------------------------------------------
-- 4. TRIGGER: AUTO-CALCULATE ORDER TOTALS FROM ORDER ITEMS
-- Whenever a new order item is inserted, update total_amount and net_amount
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_update_order_totals_on_item_insert;
CREATE TRIGGER trg_update_order_totals_on_item_insert
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    UPDATE orders
    SET 
        total_amount = (
            SELECT COALESCE(SUM(subtotal), 0.0) 
            FROM order_items 
            WHERE order_id = NEW.order_id
        ),
        net_amount = (
            SELECT (COALESCE(SUM(subtotal), 0.0) + delivery_fee - discount_amount)
            FROM orders
            CROSS JOIN (SELECT COALESCE(SUM(subtotal), 0.0) AS subtotal FROM order_items WHERE order_id = NEW.order_id)
            WHERE orders.order_id = NEW.order_id
        )
    WHERE order_id = NEW.order_id;
END;
