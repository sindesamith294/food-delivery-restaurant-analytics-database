"""
Food Delivery & Restaurant Analytics Database
Interactive Web Dashboard & SQL API Server
Zero external dependencies - uses standard library http.server and sqlite3.
"""

import os
import sys
import json
import time
import sqlite3
import mimetypes
from urllib.parse import urlparse, parse_qs
from http.server import HTTPServer, BaseHTTPRequestHandler

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DB_PATH = os.path.join(BASE_DIR, "database", "food_delivery.db")
PUBLIC_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "public")
PORT = 5050

def get_db_connection():
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    return conn

class AnalyticsRequestHandler(BaseHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        super().end_headers()

    def do_OPTIONS(self):
        self.send_response(204)
        self.end_headers()

    def send_json(self, data, status_code=200):
        response_bytes = json.dumps(data).encode("utf-8")
        self.send_response(status_code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(response_bytes)))
        self.end_headers()
        self.wfile.write(response_bytes)

    def do_GET(self):
        parsed = urlparse(self.path)
        path = parsed.path
        query_params = parse_qs(parsed.query)

        if path == "/api/metrics":
            self.handle_metrics()
        elif path == "/api/top-dishes":
            self.handle_top_dishes()
        elif path == "/api/peak-hours":
            self.handle_peak_hours()
        elif path == "/api/restaurants-revenue":
            self.handle_restaurants_revenue()
        elif path == "/api/tables":
            self.handle_tables_list()
        elif path.startswith("/api/table/"):
            table_name = path[len("/api/table/"):]
            self.handle_table_data(table_name, query_params)
        elif path == "/api/schema":
            self.handle_schema_metadata()
        else:
            self.serve_static_file(path)

    def do_POST(self):
        parsed = urlparse(self.path)
        if parsed.path == "/api/query":
            self.handle_custom_query()
        else:
            self.send_json({"error": "Endpoint not found"}, 404)

    def handle_metrics(self):
        try:
            conn = get_db_connection()
            c = conn.cursor()

            c.execute("SELECT COUNT(*) FROM orders WHERE order_status = 'DELIVERED';")
            delivered_orders = c.fetchone()[0]

            c.execute("SELECT ROUND(COALESCE(SUM(net_amount), 0), 2) FROM orders WHERE order_status = 'DELIVERED';")
            total_net_sales = c.fetchone()[0]

            c.execute("""
                SELECT ROUND(COALESCE(SUM(o.net_amount * (r.commission_rate / 100.0)), 0), 2)
                FROM orders o
                JOIN restaurants r ON o.restaurant_id = r.restaurant_id
                WHERE o.order_status = 'DELIVERED';
            """)
            platform_commission = c.fetchone()[0]

            c.execute("SELECT COUNT(*) FROM restaurants WHERE is_active = 1;")
            active_restaurants = c.fetchone()[0]

            c.execute("SELECT COUNT(*) FROM customers;")
            total_customers = c.fetchone()[0]

            c.execute("SELECT COUNT(*) FROM delivery_partners;")
            total_riders = c.fetchone()[0]

            c.execute("""
                SELECT hour_of_day, total_orders 
                FROM v_peak_ordering_hours 
                ORDER BY total_orders DESC 
                LIMIT 1;
            """)
            peak_row = c.fetchone()
            peak_hour = f"{peak_row['hour_of_day']:02d}:00 hrs" if peak_row else "13:00 hrs"

            c.execute("""
                SELECT ROUND(AVG((strftime('%s', delivered_time) - strftime('%s', pickup_time))/60.0), 1)
                FROM deliveries
                WHERE delivery_status = 'DELIVERED' AND delivered_time IS NOT NULL;
            """)
            avg_delivery_time = c.fetchone()[0] or 23.5

            conn.close()

            self.send_json({
                "delivered_orders": delivered_orders,
                "total_net_sales": total_net_sales,
                "platform_commission": platform_commission,
                "active_restaurants": active_restaurants,
                "total_customers": total_customers,
                "total_riders": total_riders,
                "peak_hour": peak_hour,
                "avg_delivery_time_mins": avg_delivery_time
            })
        except Exception as e:
            self.send_json({"error": str(e)}, 500)

    def handle_top_dishes(self):
        try:
            conn = get_db_connection()
            c = conn.cursor()
            c.execute("SELECT * FROM v_top_selling_dishes LIMIT 15;")
            rows = [dict(r) for r in c.fetchall()]
            conn.close()
            self.send_json({"dishes": rows})
        except Exception as e:
            self.send_json({"error": str(e)}, 500)

    def handle_peak_hours(self):
        try:
            conn = get_db_connection()
            c = conn.cursor()
            c.execute("SELECT * FROM v_peak_ordering_hours ORDER BY hour_of_day ASC;")
            rows = [dict(r) for r in c.fetchall()]
            conn.close()
            self.send_json({"hours": rows})
        except Exception as e:
            self.send_json({"error": str(e)}, 500)

    def handle_restaurants_revenue(self):
        try:
            conn = get_db_connection()
            c = conn.cursor()
            c.execute("SELECT * FROM v_restaurant_revenue_summary ORDER BY net_revenue DESC;")
            rows = [dict(r) for r in c.fetchall()]
            conn.close()
            self.send_json({"restaurants": rows})
        except Exception as e:
            self.send_json({"error": str(e)}, 500)

    def handle_tables_list(self):
        try:
            conn = get_db_connection()
            c = conn.cursor()
            c.execute("""
                SELECT name, type FROM sqlite_master 
                WHERE type IN ('table', 'view') AND name NOT LIKE 'sqlite_%'
                ORDER BY type ASC, name ASC;
            """)
            items = []
            for row in c.fetchall():
                name = row['name']
                t_type = row['type']
                try:
                    c.execute(f"SELECT COUNT(*) FROM {name};")
                    count = c.fetchone()[0]
                except Exception:
                    count = 0
                items.append({"name": name, "type": t_type, "count": count})
            conn.close()
            self.send_json({"tables": items})
        except Exception as e:
            self.send_json({"error": str(e)}, 500)

    def handle_table_data(self, table_name, query_params):
        try:
            limit = int(query_params.get("limit", [50])[0])
            offset = int(query_params.get("offset", [0])[0])
            search = query_params.get("search", [""])[0].strip()

            conn = get_db_connection()
            c = conn.cursor()

            # Sanitize table name against sqlite_master
            c.execute("SELECT name FROM sqlite_master WHERE name = ? AND type IN ('table', 'view');", (table_name,))
            valid = c.fetchone()
            if not valid:
                conn.close()
                self.send_json({"error": f"Invalid table or view: {table_name}"}, 400)
                return

            # Get column info
            c.execute(f"PRAGMA table_info({table_name});")
            col_info = c.fetchall()
            columns = [c_row['name'] for c_row in col_info] if col_info else []

            # If it's a view, PRAGMA table_info might be empty in older versions; fallback to select 1 row
            if not columns:
                c.execute(f"SELECT * FROM {table_name} LIMIT 1;")
                if c.description:
                    columns = [d[0] for d in c.description]

            # Query count and rows
            count_query = f"SELECT COUNT(*) FROM {table_name}"
            data_query = f"SELECT * FROM {table_name}"
            params = []

            if search and columns:
                search_clauses = [f"CAST({col} AS TEXT) LIKE ?" for col in columns]
                where_clause = " WHERE " + " OR ".join(search_clauses)
                count_query += where_clause
                data_query += where_clause
                params = [f"%{search}%"] * len(columns)

            c.execute(count_query, params)
            total_records = c.fetchone()[0]

            data_query += f" LIMIT {limit} OFFSET {offset};"
            c.execute(data_query, params)
            rows = [dict(r) for r in c.fetchall()]

            conn.close()
            self.send_json({
                "table": table_name,
                "columns": columns,
                "total": total_records,
                "limit": limit,
                "offset": offset,
                "rows": rows
            })
        except Exception as e:
            self.send_json({"error": str(e)}, 500)

    def handle_schema_metadata(self):
        try:
            conn = get_db_connection()
            c = conn.cursor()

            c.execute("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%';")
            table_names = [r['name'] for r in c.fetchall()]

            schema = {}
            for t in table_names:
                c.execute(f"PRAGMA table_info({t});")
                cols = [dict(r) for r in c.fetchall()]

                c.execute(f"PRAGMA foreign_key_list({t});")
                fks = [dict(r) for r in c.fetchall()]

                c.execute(f"PRAGMA index_list({t});")
                indexes = [dict(r) for r in c.fetchall()]

                schema[t] = {
                    "columns": cols,
                    "foreign_keys": fks,
                    "indexes": indexes
                }

            conn.close()
            self.send_json({"schema": schema})
        except Exception as e:
            self.send_json({"error": str(e)}, 500)

    def handle_custom_query(self):
        content_length = int(self.headers.get("Content-Length", 0))
        raw_body = self.rfile.read(content_length).decode("utf-8")

        try:
            body = json.loads(raw_body)
            sql = body.get("sql", "").strip()

            if not sql:
                self.send_json({"error": "Empty SQL query provided"}, 400)
                return

            start_time = time.time()
            conn = get_db_connection()
            c = conn.cursor()

            # Execute query
            c.execute(sql)
            duration_ms = round((time.time() - start_time) * 1000, 2)

            if c.description:
                columns = [d[0] for d in c.description]
                fetched_rows = c.fetchall()
                rows = [list(r) for r in fetched_rows]
                row_count = len(rows)
            else:
                conn.commit()
                columns = ["Status"]
                rows = [["Query executed successfully (affected rows: {})".format(c.rowcount)]]
                row_count = c.rowcount

            conn.close()

            self.send_json({
                "success": True,
                "columns": columns,
                "rows": rows,
                "rowCount": row_count,
                "executionTimeMs": duration_ms
            })
        except Exception as e:
            self.send_json({
                "success": False,
                "error": str(e)
            }, 400)

    def serve_static_file(self, path):
        if path == "/" or path == "":
            path = "/index.html"

        # Sanitize path to prevent directory traversal
        clean_path = os.path.normpath(path.lstrip("/"))
        file_path = os.path.join(PUBLIC_DIR, clean_path)

        if not file_path.startswith(PUBLIC_DIR) or not os.path.isfile(file_path):
            self.send_response(404)
            self.send_header("Content-Type", "text/plain")
            self.end_headers()
            self.wfile.write(b"404 Not Found")
            return

        mime_type, _ = mimetypes.guess_type(file_path)
        mime_type = mime_type or "application/octet-stream"

        try:
            with open(file_path, "rb") as f:
                content = f.read()

            self.send_response(200)
            self.send_header("Content-Type", mime_type)
            self.send_header("Content-Length", str(len(content)))
            self.end_headers()
            self.wfile.write(content)
        except Exception as e:
            self.send_response(500)
            self.end_headers()
            self.wfile.write(str(e).encode("utf-8"))

def run():
    # Verify DB existence
    if not os.path.exists(DB_PATH):
        print("Database not found! Initializing automatically...")
        import database.db_setup as setup
        setup.main()

    server_address = ("127.0.0.1", PORT)
    httpd = HTTPServer(server_address, AnalyticsRequestHandler)
    print("=" * 70)
    print("  FOOD DELIVERY & RESTAURANT ANALYTICS DASHBOARD")
    print(f"  Live Server running at: http://127.0.0.1:{PORT}")
    print("=" * 70)
    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        print("\nShutting down server...")
        httpd.server_close()

if __name__ == "__main__":
    run()
