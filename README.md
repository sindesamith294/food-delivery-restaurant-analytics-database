# Food Delivery & Restaurant Analytics Database

[![SQL](https://img.shields.io/badge/SQL-Analytics-4479A1?logo=sqlite&logoColor=white)](sql/05_analytics_queries.sql)
[![SQLite](https://img.shields.io/badge/SQLite-3-003B57?logo=sqlite&logoColor=white)](https://www.sqlite.org/)
[![Python](https://img.shields.io/badge/Python-3.10%2B-3776AB?logo=python&logoColor=white)](https://www.python.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

[Quick Start](#quick-start) • [Architecture](#architecture-and-data-pipeline) • [Repository Structure](#project-repository-structure) • [Core SQL Queries](#core-sql-analytical-queries) • [Documentation](#detailed-documentation-links) • [License](#license)


An end-to-end relational database management project designed to manage restaurants, menus, customers, orders, delivery partners, and payments, with deep analytical intelligence to uncover **top-selling dishes**, **peak ordering rush hours**, and **restaurant revenue**.

**Key Technical Focus Areas:**
- **Advanced SQL Joins**: Multi-table INNER JOINs, LEFT OUTER JOINs, SELF JOINs, and 5-table lifecycle joins.
- **Aggregate Queries**: `SUM`, `COUNT`, `AVG`, `strftime('%H')` temporal bucketing, `HAVING` filters, and Window functions (`DENSE_RANK() OVER (PARTITION BY ...)`).
- **Database Views**: 6 specialized BI virtual relations (`v_top_selling_dishes`, `v_peak_ordering_hours`, `v_restaurant_revenue_summary`, etc.).
- **Indexing & Execution Plans**: 15 custom B-Tree indexes, composite covering indexes, and `EXPLAIN QUERY PLAN` validation.
- **Triggers & Auditing**: Automatic loyalty point accrual, rider delivery counters, and order status transition audit logging.
- **Interactive Web App**: Zero-dependency visual dashboard & live SQL console running on Python + SQLite.

---

## Quick Start

### 1. Initialize and Seed Database
Runs migrations, enforces foreign keys, builds 15 indexes, compiles 6 views, and loads realistic sample data (12 restaurants, 48 menu items, 25 customers, 15 delivery partners, 62 multi-item orders):

```bash
python database/db_setup.py
```

### 2. Run Analytics from the Terminal
Outputs clean tabular reports for Top 10 Best-Selling Dishes, Peak Ordering Hours, Restaurant Revenue & Platform Commission, Customer Lifetime Value, and Rider Efficiency:

```bash
python database/run_queries.py
```

### 3. Launch the Visual Analytics Web Dashboard & SQL Console
Starts the local API server and serves the modern dark-mode analytics dashboard at `http://127.0.0.1:5050/`:

```bash
python web/server.py
```
Open **[http://127.0.0.1:5050/](http://127.0.0.1:5050/)** in your web browser.

---

---

## Architecture and Data Pipeline

```mermaid
flowchart LR
    subgraph SQL["SQL Schema and Analytics Layer"]
        Schema["01_schema.sql (10 Tables)"]
        Indexes["02_indexes.sql (15 Indexes)"]
        Views["03_views.sql (6 BI Views)"]
        Seed["04_seed_data.sql"]
        Triggers["06_stored_procedures_triggers.sql"]
    end

    subgraph Build["Database Engine"]
        Setup["database/db_setup.py"]
        SQLite[("database/food_delivery.db")]
    end

    subgraph Consumers["Analytics Outputs"]
        CLI["database/run_queries.py (CLI Reports)"]
        Web["web/server.py (Dashboard and SQL Console)"]
    end

    Schema --> Setup
    Indexes --> Setup
    Views --> Setup
    Seed --> Setup
    Triggers --> Setup
    Setup --> SQLite
    SQLite --> CLI
    SQLite --> Web
```
## Project Repository Structure

```
food-delivery-restaurant-analytics-database/
├── sql/
│   ├── 01_schema.sql                      # DDL: 10 Tables, Constraints, PKs, FKs, Checks
│   ├── 02_indexes.sql                     # 15 B-Tree & Composite Covering Indexes
│   ├── 03_views.sql                       # 6 Analytical & BI Database Views
│   ├── 04_seed_data.sql                   # Realistic multi-city dataset
│   ├── 05_analytics_queries.sql           # Core analytical SQL queries & EXPLAIN plans
│   └── 06_stored_procedures_triggers.sql  # Event automation triggers & audit log table
├── database/
│   ├── db_setup.py                        # Automated database build & seed script
│   ├── run_queries.py                     # CLI tabular analytics runner
│   └── food_delivery.db                   # Generated SQLite database file
├── web/
│   ├── server.py                          # Built-in Python HTTP & SQL API Server (port 5050)
│   └── public/
│       ├── index.html                     # Dashboard UI, KPI cards, visual charts, SQL editor
│       ├── style.css                      # Modern glassmorphism dark theme
│       └── app.js                         # Interactive charts, SQL runner, table browser
├── ER_DIAGRAM.md                          # Mermaid ER diagram & normalization (1NF-3NF)
├── ANALYTICS_REPORT.md                    # Detailed technical report on Joins, Aggregates & Indexes
└── README.md                              # This documentation guide
```

---

## Core SQL Analytical Queries

### 1. Top-Selling Dishes (Multi-Table Join + Aggregates)
```sql
SELECT 
    m.item_name,
    r.name AS restaurant_name,
    r.city,
    m.price AS unit_price,
    SUM(oi.quantity) AS total_units_sold,
    ROUND(SUM(oi.subtotal), 2) AS total_revenue
FROM order_items oi
INNER JOIN menu_items m ON oi.item_id = m.item_id
INNER JOIN restaurants r ON m.restaurant_id = r.restaurant_id
INNER JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'DELIVERED'
GROUP BY m.item_id, m.item_name, r.name, r.city, m.price
ORDER BY total_units_sold DESC
LIMIT 10;
```

### 2. Peak Ordering Hours (Date/Time Temporal Aggregation)
```sql
SELECT 
    CAST(strftime('%H', order_datetime) AS INTEGER) AS hour_of_day,
    CASE 
        WHEN CAST(strftime('%H', order_datetime) AS INTEGER) BETWEEN 12 AND 14 THEN 'Lunch Rush'
        WHEN CAST(strftime('%H', order_datetime) AS INTEGER) BETWEEN 19 AND 22 THEN 'Dinner Peak'
        WHEN CAST(strftime('%H', order_datetime) AS INTEGER) BETWEEN 15 AND 18 THEN 'Snack Window'
        ELSE 'Off-Peak / Late Night'
    END AS period_label,
    COUNT(order_id) AS total_orders,
    ROUND(SUM(net_amount), 2) AS gross_sales,
    ROUND(AVG(net_amount), 2) AS avg_ticket_size
FROM orders
GROUP BY hour_of_day
ORDER BY total_orders DESC;
```

### 3. Restaurant Revenue & Platform Commission Scorecard
```sql
SELECT 
    r.restaurant_id,
    r.name AS restaurant_name,
    r.cuisine_type,
    r.city,
    r.commission_rate AS commission_pct,
    COUNT(o.order_id) AS total_orders,
    SUM(CASE WHEN o.order_status = 'DELIVERED' THEN 1 ELSE 0 END) AS delivered_orders,
    ROUND(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN o.net_amount ELSE 0 END), 2) AS net_revenue,
    ROUND(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN (o.net_amount * (r.commission_rate / 100.0)) ELSE 0 END), 2) AS platform_commission_earned,
    ROUND(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN (o.net_amount * (1.0 - (r.commission_rate / 100.0))) ELSE 0 END), 2) AS restaurant_net_payout
FROM restaurants r
LEFT JOIN orders o ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.name, r.cuisine_type, r.city, r.commission_rate
ORDER BY net_revenue DESC;
```

---

## Detailed Documentation Links

- [ER_DIAGRAM.md](ER_DIAGRAM.md) — Mermaid visual diagram, relational mapping, Normalization proofs (1NF, 2NF, 3NF).
- [ANALYTICS_REPORT.md](ANALYTICS_REPORT.md) — Deep dive into join execution paths, subqueries, views, and index explain plans.
- [sql/01_schema.sql](sql/01_schema.sql) — Raw DDL script.
- [sql/05_analytics_queries.sql](sql/05_analytics_queries.sql) — Full SQL queries suite.

---

## License

This project is licensed under the [MIT License](LICENSE).
