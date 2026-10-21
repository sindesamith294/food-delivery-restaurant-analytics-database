"""
Food Delivery & Restaurant Analytics Database
Interactive Analytics Query Runner
"""

import os
import sqlite3
import sys

# Ensure UTF-8 output on Windows consoles
if hasattr(sys.stdout, 'reconfigure'):
    try:
        sys.stdout.reconfigure(encoding='utf-8', errors='replace')
    except Exception:
        pass

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DB_PATH = os.path.join(BASE_DIR, "database", "food_delivery.db")

def print_table(title, headers, rows):
    print("\n" + "=" * 90)
    print(f"  {title.upper()}")
    print("=" * 90)
    if not rows:
        print("  (No rows returned)")
        return

    # Calculate column widths
    widths = [len(str(h)) for h in headers]
    for row in rows:
        for i, val in enumerate(row):
            widths[i] = max(widths[i], len(str(val) if val is not None else "NULL"))

    # Cap max column width for neat display
    widths = [min(w, 40) for w in widths]

    header_line = " | ".join(f"{str(headers[i]):<{widths[i]}}" for i in range(len(headers)))
    sep_line = "-+-".join("-" * widths[i] for i in range(len(headers)))

    print(header_line)
    print(sep_line)
    for row in rows:
        line_parts = []
        for i, val in enumerate(row):
            str_val = str(val) if val is not None else "NULL"
            if len(str_val) > widths[i]:
                str_val = str_val[:widths[i]-3] + "..."
            line_parts.append(f"{str_val:<{widths[i]}}")
        print(" | ".join(line_parts))
    print(f"Total Rows: {len(rows)}")

def run_top_selling_dishes(cursor):
    query = """
    SELECT 
        m.item_name AS 'Dish Name',
        r.name AS 'Restaurant',
        CASE WHEN m.is_veg = 1 THEN 'Veg' ELSE 'Non-Veg' END AS 'Type',
        PRINTF('Rs.%.2f', m.price) AS 'Price',
        SUM(oi.quantity) AS 'Units Sold',
        PRINTF('Rs.%.2f', SUM(oi.subtotal)) AS 'Total Revenue'
    FROM order_items oi
    JOIN menu_items m ON oi.item_id = m.item_id
    JOIN restaurants r ON m.restaurant_id = r.restaurant_id
    JOIN orders o ON oi.order_id = o.order_id
    WHERE o.order_status = 'DELIVERED'
    GROUP BY m.item_id, m.item_name, r.name, m.is_veg, m.price
    ORDER BY SUM(oi.quantity) DESC, SUM(oi.subtotal) DESC
    LIMIT 10;
    """
    cursor.execute(query)
    headers = [d[0] for d in cursor.description]
    print_table("Top 10 Best-Selling Dishes (Joins + Aggregation)", headers, cursor.fetchall())

def run_peak_ordering_hours(cursor):
    query = """
    SELECT 
        PRINTF('%02d:00 hrs', CAST(strftime('%H', order_datetime) AS INTEGER)) AS 'Time Slot',
        CASE 
            WHEN CAST(strftime('%H', order_datetime) AS INTEGER) BETWEEN 12 AND 14 THEN 'Lunch Rush'
            WHEN CAST(strftime('%H', order_datetime) AS INTEGER) BETWEEN 19 AND 22 THEN 'Dinner Peak'
            WHEN CAST(strftime('%H', order_datetime) AS INTEGER) BETWEEN 15 AND 18 THEN 'Snack Window'
            WHEN CAST(strftime('%H', order_datetime) AS INTEGER) >= 23 OR CAST(strftime('%H', order_datetime) AS INTEGER) <= 3 THEN 'Late Night'
            ELSE 'Breakfast/Off-Peak'
        END AS 'Period',
        COUNT(order_id) AS 'Order Count',
        PRINTF('Rs.%.2f', SUM(net_amount)) AS 'Total Sales',
        PRINTF('Rs.%.2f', AVG(net_amount)) AS 'Avg Order Value'
    FROM orders
    GROUP BY CAST(strftime('%H', order_datetime) AS INTEGER)
    ORDER BY COUNT(order_id) DESC;
    """
    cursor.execute(query)
    headers = [d[0] for d in cursor.description]
    print_table("Peak Ordering Hours Distribution (Temporal Aggregates)", headers, cursor.fetchall())

def run_restaurant_revenue(cursor):
    query = """
    SELECT 
        r.name AS 'Restaurant',
        r.city AS 'City',
        r.cuisine_type AS 'Cuisine',
        COUNT(o.order_id) AS 'Orders Placed',
        SUM(CASE WHEN o.order_status = 'DELIVERED' THEN 1 ELSE 0 END) AS 'Delivered',
        PRINTF('Rs.%.2f', COALESCE(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN o.net_amount ELSE 0 END), 0)) AS 'Net Sales',
        PRINTF('Rs.%.2f', COALESCE(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN o.net_amount * (r.commission_rate/100.0) ELSE 0 END), 0)) AS 'Commission',
        PRINTF('Rs.%.2f', COALESCE(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN o.net_amount * (1.0 - r.commission_rate/100.0) ELSE 0 END), 0)) AS 'Net Payout'
    FROM restaurants r
    LEFT JOIN orders o ON r.restaurant_id = o.restaurant_id
    GROUP BY r.restaurant_id, r.name, r.city, r.cuisine_type, r.commission_rate
    ORDER BY SUM(CASE WHEN o.order_status = 'DELIVERED' THEN o.net_amount ELSE 0 END) DESC;
    """
    cursor.execute(query)
    headers = [d[0] for d in cursor.description]
    print_table("Restaurant Revenue & Commission Breakdown (Left Join + Aggregates)", headers, cursor.fetchall())

def run_customer_tiers(cursor):
    query = """
    SELECT 
        customer_name AS 'Customer Name',
        city AS 'City',
        total_orders AS 'Orders',
        PRINTF('Rs.%.2f', total_spent) AS 'Total Spent',
        customer_tier AS 'Loyalty Tier',
        loyalty_points AS 'Points'
    FROM v_customer_lifetime_value
    ORDER BY total_spent DESC
    LIMIT 10;
    """
    cursor.execute(query)
    headers = [d[0] for d in cursor.description]
    print_table("Top Customers by Lifetime Value (From View: v_customer_lifetime_value)", headers, cursor.fetchall())

def run_delivery_stats(cursor):
    query = """
    SELECT 
        partner_name AS 'Rider Name',
        vehicle_type AS 'Vehicle',
        completed_deliveries AS 'Completed Trips',
        PRINTF('%.1f km', total_distance_km) AS 'Distance',
        PRINTF('%.1f mins', avg_transit_duration_minutes) AS 'Avg Time',
        PRINTF('Rs.%.2f', total_payout_earned) AS 'Total Earnings'
    FROM v_delivery_partner_performance
    WHERE completed_deliveries > 0
    ORDER BY completed_deliveries DESC
    LIMIT 10;
    """
    cursor.execute(query)
    headers = [d[0] for d in cursor.description]
    print_table("Delivery Partner Efficiency (From View: v_delivery_partner_performance)", headers, cursor.fetchall())

def main():
    if not os.path.exists(DB_PATH):
        print("Database not found! Running setup first...")
        import db_setup
        db_setup.main()

    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()

    print("\n" + "#" * 70)
    print("   FOOD DELIVERY & RESTAURANT ANALYTICS DATABASE")
    print("   SQL Analytics Engine - Demonstration of Joins, Aggregates & Views")
    print("#" * 70)

    try:
        run_top_selling_dishes(cursor)
        run_peak_ordering_hours(cursor)
        run_restaurant_revenue(cursor)
        run_customer_tiers(cursor)
        run_delivery_stats(cursor)
        print("\nAll analytics reports generated successfully!\n")
    finally:
        conn.close()

if __name__ == "__main__":
    main()
