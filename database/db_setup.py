"""
Food Delivery & Restaurant Analytics Database
Database Initialization & Seeding Script
"""

import os
import sqlite3
import sys

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DB_PATH = os.path.join(BASE_DIR, "database", "food_delivery.db")
SQL_DIR = os.path.join(BASE_DIR, "sql")

def execute_sql_file(cursor, file_path):
    print(f"-> Executing: {os.path.basename(file_path)}...")
    with open(file_path, "r", encoding="utf-8") as f:
        sql_content = f.read()
    cursor.executescript(sql_content)

def main():
    print("=" * 70)
    print("  FOOD DELIVERY & RESTAURANT ANALYTICS DATABASE SETUP")
    print("=" * 70)
    print(f"Target SQLite Database: {DB_PATH}")

    os.makedirs(os.path.dirname(DB_PATH), exist_ok=True)

    if os.path.exists(DB_PATH):
        print("Existing database found. Refreshing...")
        try:
            os.remove(DB_PATH)
        except Exception as e:
            print(f"Note: Could not remove old file ({e}), continuing with overwrite.")

    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()

    try:
        cursor.execute("PRAGMA foreign_keys = ON;")

        # Order of execution
        sql_files = [
            "01_schema.sql",
            "02_indexes.sql",
            "03_views.sql",
            "04_seed_data.sql",
            "06_stored_procedures_triggers.sql"
        ]

        for file_name in sql_files:
            file_path = os.path.join(SQL_DIR, file_name)
            if not os.path.exists(file_path):
                print(f"Error: Required SQL file not found: {file_path}")
                sys.exit(1)
            execute_sql_file(cursor, file_path)

        conn.commit()
        print("\nAll SQL files executed successfully!")

        # Verification of record counts
        tables = [
            "restaurants",
            "menu_categories",
            "menu_items",
            "customers",
            "delivery_partners",
            "orders",
            "order_items",
            "payments",
            "deliveries",
            "reviews",
            "order_status_audit"
        ]

        print("\n" + "-" * 45)
        print(f"{'Table Name':<25} | {'Row Count':>10}")
        print("-" * 45)
        for tbl in tables:
            cursor.execute(f"SELECT COUNT(*) FROM {tbl};")
            count = cursor.fetchone()[0]
            print(f"{tbl:<25} | {count:>10}")
        print("-" * 45)

        # Verification of views
        views = [
            "v_top_selling_dishes",
            "v_peak_ordering_hours",
            "v_restaurant_revenue_summary",
            "v_customer_lifetime_value",
            "v_delivery_partner_performance",
            "v_active_orders_tracking"
        ]

        print(f"\n{'View Name':<35} | {'Row Count':>10}")
        print("-" * 50)
        for view in views:
            cursor.execute(f"SELECT COUNT(*) FROM {view};")
            count = cursor.fetchone()[0]
            print(f"{view:<35} | {count:>10}")
        print("-" * 50)

        # Verification of indexes
        cursor.execute("SELECT name, tbl_name FROM sqlite_master WHERE type='index' AND name NOT LIKE 'sqlite_autoindex%';")
        indexes = cursor.fetchall()
        print(f"\nTotal Custom Indexes Created: {len(indexes)}")
        for idx, tbl in indexes[:6]:
            print(f"  * {idx} on table '{tbl}'")
        if len(indexes) > 6:
            print(f"  * ... and {len(indexes)-6} more indexes.")

        print("\nDatabase initialization complete and verified!")
    except Exception as ex:
        print(f"\nError during database setup: {ex}")
        conn.rollback()
        raise
    finally:
        conn.close()

if __name__ == "__main__":
    main()
