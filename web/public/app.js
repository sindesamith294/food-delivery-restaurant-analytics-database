/**
 * Food Delivery & Restaurant Analytics Database
 * Interactive Dashboard & SQL Playground Frontend
 */

document.addEventListener('DOMContentLoaded', () => {
  initTabs();
  loadDashboardMetrics();
  loadPeakHoursChart();
  loadTopDishes();
  loadRestaurantsScorecard();
  initSqlConsole();
  initTableBrowser();
  loadSchemaExplorer();
});

// ============================================================================
// 1. Navigation Tabs
// ============================================================================
function initTabs() {
  const tabs = document.querySelectorAll('.nav-tab');
  tabs.forEach(tab => {
    tab.addEventListener('click', () => {
      tabs.forEach(t => t.classList.remove('active'));
      document.querySelectorAll('.tab-content').forEach(c => c.classList.remove('active'));

      tab.classList.add('active');
      const targetId = tab.getAttribute('data-tab');
      const contentEl = document.getElementById(targetId);
      if (contentEl) {
        contentEl.classList.add('active');
      }
    });
  });
}

// ============================================================================
// 2. Dashboard KPIs & Metrics
// ============================================================================
async function loadDashboardMetrics() {
  try {
    const res = await fetch('/api/metrics');
    const data = await res.json();

    document.getElementById('kpi-net-sales').textContent = `₹${formatNumber(data.total_net_sales)}`;
    document.getElementById('kpi-orders-count').textContent = `${data.delivered_orders} Delivered Orders (${data.active_restaurants} Restaurants)`;
    document.getElementById('kpi-commission').textContent = `₹${formatNumber(data.platform_commission)}`;
    document.getElementById('kpi-peak-hour').textContent = data.peak_hour;
    document.getElementById('kpi-avg-time').textContent = `${data.avg_delivery_time_mins} mins`;
  } catch (err) {
    console.error('Failed to load metrics:', err);
  }
}

// ============================================================================
// 3. Peak Ordering Hours Custom Visual Bar Chart
// ============================================================================
async function loadPeakHoursChart() {
  const container = document.getElementById('peak-hours-chart');
  try {
    const res = await fetch('/api/peak-hours');
    const data = await res.json();
    const hours = data.hours || [];

    if (hours.length === 0) {
      container.innerHTML = '<p class="text-muted text-center" style="margin:auto;">No hourly data available</p>';
      return;
    }

    // Determine max orders for scaling
    const maxOrders = Math.max(...hours.map(h => h.total_orders), 1);

    // Build a 24-hour map (0 to 23)
    const hourMap = {};
    hours.forEach(h => { hourMap[h.hour_of_day] = h; });

    let chartHtml = '';
    for (let h = 0; h < 24; h++) {
      const entry = hourMap[h] || { hour_of_day: h, total_orders: 0, gross_sales: 0, avg_order_value: 0 };
      const pctHeight = Math.max((entry.total_orders / maxOrders) * 100, 3);

      // Period color classification
      let barClass = 'bar-offpeak';
      let periodName = 'Off-Peak';
      if (h >= 12 && h <= 14) {
        barClass = 'bar-lunch';
        periodName = 'Lunch Rush';
      } else if (h >= 19 && h <= 22) {
        barClass = 'bar-dinner';
        periodName = 'Dinner Peak';
      } else if (h >= 15 && h <= 18) {
        barClass = 'bar-snack';
        periodName = 'Afternoon Snack';
      } else if (h >= 23 || h <= 3) {
        barClass = 'bar-night';
        periodName = 'Late Night';
      }

      chartHtml += `
        <div class="bar-col">
          <div class="bar-tooltip">
            <strong>${pad(h)}:00 hrs &bull; ${periodName}</strong><br>
            Orders: <strong>${entry.total_orders}</strong><br>
            Sales: ₹${formatNumber(entry.gross_sales || 0)}<br>
            AOV: ₹${formatNumber(entry.avg_order_value || 0)}
          </div>
          <div class="bar-fill ${barClass}" style="height: ${pctHeight}%;"></div>
          <span class="bar-label">${h % 3 === 0 ? pad(h) : ''}</span>
        </div>
      `;
    }

    container.innerHTML = chartHtml;
  } catch (err) {
    container.innerHTML = `<p class="text-muted text-center" style="margin:auto;">Error loading chart: ${err.message}</p>`;
  }
}

// ============================================================================
// 4. Top-Selling Dishes Leaderboard
// ============================================================================
let allTopDishes = [];

async function loadTopDishes() {
  const container = document.getElementById('top-dishes-container');
  try {
    const res = await fetch('/api/top-dishes');
    const data = await res.json();
    allTopDishes = data.dishes || [];
    renderTopDishes('all');

    // Filter pill buttons
    document.querySelectorAll('.filter-pills .pill-btn').forEach(btn => {
      btn.addEventListener('click', (e) => {
        document.querySelectorAll('.filter-pills .pill-btn').forEach(b => b.classList.remove('active'));
        btn.classList.add('active');
        renderTopDishes(btn.getAttribute('data-filter'));
      });
    });
  } catch (err) {
    container.innerHTML = `<p class="text-muted text-center" style="margin:auto;">Error loading dishes: ${err.message}</p>`;
  }
}

function renderTopDishes(filter) {
  const container = document.getElementById('top-dishes-container');
  let list = allTopDishes;

  if (filter === 'veg') {
    list = list.filter(d => d.is_veg === 1);
  } else if (filter === 'non-veg') {
    list = list.filter(d => d.is_veg === 0);
  }

  if (list.length === 0) {
    container.innerHTML = '<p class="text-muted text-center" style="margin:auto; padding: 2rem;">No dishes match filter</p>';
    return;
  }

  container.innerHTML = list.slice(0, 10).map((dish, idx) => `
    <div class="dish-item">
      <div class="dish-info">
        <span class="dish-rank">#${idx + 1}</span>
        <div class="dish-veg-badge ${dish.is_veg === 0 ? 'non-veg' : ''}" title="${dish.is_veg === 1 ? 'Vegetarian' : 'Non-Vegetarian'}"></div>
        <div>
          <div class="dish-title">${escapeHtml(dish.item_name)}</div>
          <div class="dish-rest">${escapeHtml(dish.restaurant_name)} &bull; ${escapeHtml(dish.category_name)}</div>
        </div>
      </div>
      <div class="dish-stats">
        <div class="dish-sales">${dish.total_units_sold} sold</div>
        <div class="dish-rev">₹${formatNumber(dish.total_revenue_generated)}</div>
      </div>
    </div>
  `).join('');
}

// ============================================================================
// 5. Restaurant Revenue & Scorecard Table
// ============================================================================
let allRestaurants = [];

async function loadRestaurantsScorecard() {
  const tbody = document.getElementById('tbody-restaurants');
  try {
    const res = await fetch('/api/restaurants-revenue');
    const data = await res.json();
    allRestaurants = data.restaurants || [];
    renderRestaurantsTable(allRestaurants);

    const searchInput = document.getElementById('restaurant-search');
    searchInput.addEventListener('input', (e) => {
      const q = e.target.value.toLowerCase().trim();
      const filtered = allRestaurants.filter(r => 
        r.restaurant_name.toLowerCase().includes(q) ||
        r.city.toLowerCase().includes(q) ||
        r.cuisine_type.toLowerCase().includes(q)
      );
      renderRestaurantsTable(filtered);
    });
  } catch (err) {
    tbody.innerHTML = `<tr><td colspan="10" class="text-center text-muted">Error loading restaurants: ${err.message}</td></tr>`;
  }
}

function renderRestaurantsTable(list) {
  const tbody = document.getElementById('tbody-restaurants');
  if (list.length === 0) {
    tbody.innerHTML = `<tr><td colspan="10" class="text-center text-muted">No restaurants matching search.</td></tr>`;
    return;
  }

  tbody.innerHTML = list.map(r => `
    <tr>
      <td><strong>${escapeHtml(r.restaurant_name)}</strong></td>
      <td>${escapeHtml(r.city)}</td>
      <td><span class="tag-pill">${escapeHtml(r.cuisine_type)}</span></td>
      <td>${r.total_orders_placed}</td>
      <td><span style="color: #34d399; font-weight: 600;">${r.delivered_orders}</span></td>
      <td>${r.cancellation_rate_pct !== null ? r.cancellation_rate_pct + '%' : '0%'}</td>
      <td><strong>₹${formatNumber(r.net_revenue)}</strong></td>
      <td style="color: #fbbf24;">₹${formatNumber(r.platform_commission_earned)} (${r.platform_commission_pct}%)</td>
      <td style="color: #34d399; font-weight: 600;">₹${formatNumber(r.restaurant_net_payout)}</td>
      <td><span class="rating-badge">★ ${r.recorded_rating.toFixed(2)}</span></td>
    </tr>
  `).join('');
}

// ============================================================================
// 6. Interactive SQL Console
// ============================================================================
const SQL_PRESETS = {
  top_dishes: `-- Focus: Multi-Table Joins & Aggregate Query (Top-Selling Dishes)
SELECT 
    m.item_name AS 'Dish Name',
    r.name AS 'Restaurant',
    r.city AS 'City',
    CASE WHEN m.is_veg = 1 THEN 'Veg' ELSE 'Non-Veg' END AS 'Diet',
    m.price AS 'Price (₹)',
    COUNT(DISTINCT oi.order_id) AS 'Orders Featured',
    SUM(oi.quantity) AS 'Units Sold',
    ROUND(SUM(oi.subtotal), 2) AS 'Total Revenue (₹)'
FROM order_items oi
INNER JOIN menu_items m ON oi.item_id = m.item_id
INNER JOIN restaurants r ON m.restaurant_id = r.restaurant_id
INNER JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'DELIVERED'
GROUP BY m.item_id, m.item_name, r.name, r.city, m.is_veg, m.price
ORDER BY SUM(oi.quantity) DESC, SUM(oi.subtotal) DESC
LIMIT 10;`,

  peak_hours: `-- Focus: Temporal Grouping & Peak Ordering Rush Hours
SELECT 
    CAST(strftime('%H', order_datetime) AS INTEGER) AS hour_24,
    PRINTF('%02d:00 - %02d:59', CAST(strftime('%H', order_datetime) AS INTEGER), CAST(strftime('%H', order_datetime) AS INTEGER)) AS time_window,
    CASE 
        WHEN CAST(strftime('%H', order_datetime) AS INTEGER) BETWEEN 12 AND 14 THEN 'Lunch Rush'
        WHEN CAST(strftime('%H', order_datetime) AS INTEGER) BETWEEN 19 AND 22 THEN 'Dinner Surge'
        WHEN CAST(strftime('%H', order_datetime) AS INTEGER) BETWEEN 15 AND 18 THEN 'Snack Window'
        WHEN CAST(strftime('%H', order_datetime) AS INTEGER) >= 23 OR CAST(strftime('%H', order_datetime) AS INTEGER) <= 3 THEN 'Late Night'
        ELSE 'Off-Hours'
    END AS period,
    COUNT(order_id) AS order_volume,
    ROUND(SUM(net_amount), 2) AS total_sales,
    ROUND(AVG(net_amount), 2) AS avg_ticket_size
FROM orders
GROUP BY hour_24
ORDER BY order_volume DESC;`,

  restaurant_pnl: `-- Focus: Restaurant Revenue, Platform Commission & Net Payouts (LEFT JOIN)
SELECT 
    r.restaurant_id,
    r.name AS restaurant_name,
    r.city,
    r.cuisine_type,
    r.commission_rate AS comm_pct,
    COUNT(o.order_id) AS total_orders,
    SUM(CASE WHEN o.order_status = 'DELIVERED' THEN 1 ELSE 0 END) AS delivered_orders,
    ROUND(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN o.total_amount ELSE 0 END), 2) AS gross_sales,
    ROUND(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN o.discount_amount ELSE 0 END), 2) AS discounts_funded,
    ROUND(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN o.net_amount ELSE 0 END), 2) AS net_revenue,
    ROUND(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN (o.net_amount * (r.commission_rate / 100.0)) ELSE 0 END), 2) AS platform_commission,
    ROUND(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN (o.net_amount * (1.0 - (r.commission_rate / 100.0))) ELSE 0 END), 2) AS restaurant_net_payout
FROM restaurants r
LEFT JOIN orders o ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.name, r.city, r.cuisine_type, r.commission_rate
ORDER BY net_revenue DESC;`,

  signature_dish: `-- Focus: Window Function (DENSE_RANK OVER PARTITION BY)
WITH DishSales AS (
    SELECT 
        r.name AS restaurant,
        m.item_name AS dish,
        m.price,
        SUM(oi.quantity) AS units_sold,
        ROUND(SUM(oi.subtotal), 2) AS gross_revenue,
        DENSE_RANK() OVER (
            PARTITION BY r.restaurant_id 
            ORDER BY SUM(oi.quantity) DESC, SUM(oi.subtotal) DESC
        ) AS rank_in_restaurant
    FROM order_items oi
    JOIN menu_items m ON oi.item_id = m.item_id
    JOIN restaurants r ON m.restaurant_id = r.restaurant_id
    JOIN orders o ON oi.order_id = o.order_id
    WHERE o.order_status = 'DELIVERED'
    GROUP BY r.restaurant_id, r.name, m.item_id, m.item_name, m.price
)
SELECT restaurant, dish AS signature_dish, price, units_sold, gross_revenue
FROM DishSales
WHERE rank_in_restaurant = 1
ORDER BY units_sold DESC;`,

  above_city_avg: `-- Focus: Correlated Subquery & HAVING Clause
SELECT 
    r.city,
    r.name AS restaurant_name,
    r.cuisine_type,
    ROUND(SUM(o.net_amount), 2) AS net_revenue
FROM restaurants r
INNER JOIN orders o ON r.restaurant_id = o.restaurant_id
WHERE o.order_status = 'DELIVERED'
GROUP BY r.restaurant_id, r.city, r.name, r.cuisine_type
HAVING SUM(o.net_amount) > (
    SELECT AVG(city_rest_sales)
    FROM (
        SELECT SUM(o2.net_amount) AS city_rest_sales
        FROM restaurants r2
        JOIN orders o2 ON r2.restaurant_id = o2.restaurant_id
        WHERE o2.order_status = 'DELIVERED' AND r2.city = r.city
        GROUP BY r2.restaurant_id
    )
)
ORDER BY r.city, net_revenue DESC;`,

  customer_rfm: `-- Focus: Customer Recency, Frequency, Monetary (RFM) Segmentation
SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.city,
    COUNT(o.order_id) AS order_frequency,
    ROUND(SUM(o.net_amount), 2) AS total_monetary_spent,
    ROUND(AVG(o.net_amount), 2) AS avg_spend_per_order,
    MAX(o.order_datetime) AS latest_order_date,
    c.loyalty_points,
    CASE 
        WHEN SUM(o.net_amount) >= 3000 THEN 'Platinum VIP'
        WHEN SUM(o.net_amount) >= 1500 THEN 'Gold Member'
        WHEN SUM(o.net_amount) >= 700  THEN 'Silver Member'
        ELSE 'Bronze Member'
    END AS customer_tier
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'DELIVERED'
GROUP BY c.customer_id, customer_name, c.city, c.loyalty_points
ORDER BY total_monetary_spent DESC;`,

  delivery_speed: `-- Focus: Date Math (Epoch timestamp difference) & Rider Efficiency
SELECT 
    dp.partner_id,
    dp.full_name AS rider_name,
    dp.vehicle_type,
    dp.rating,
    COUNT(d.delivery_id) AS completed_trips,
    ROUND(AVG(d.distance_km), 2) AS avg_distance_km,
    ROUND(
        AVG((strftime('%s', d.delivered_time) - strftime('%s', d.pickup_time)) / 60.0), 
        1
    ) AS avg_transit_minutes,
    ROUND(SUM(d.partner_payout), 2) AS total_earnings
FROM delivery_partners dp
INNER JOIN deliveries d ON dp.partner_id = d.partner_id
WHERE d.delivery_status = 'DELIVERED' 
  AND d.delivered_time IS NOT NULL 
  AND d.pickup_time IS NOT NULL
GROUP BY dp.partner_id, dp.full_name, dp.vehicle_type, dp.rating
ORDER BY completed_trips DESC, avg_transit_minutes ASC;`,

  order_journey: `-- Focus: Full End-to-End 5-Table Join
SELECT 
    o.order_id,
    o.order_datetime,
    c.first_name || ' ' || c.last_name AS customer,
    r.name AS restaurant,
    o.net_amount AS total_bill,
    p.payment_method,
    p.payment_status,
    COALESCE(dp.full_name, 'Unassigned') AS rider,
    d.delivery_status,
    d.distance_km,
    ROUND((strftime('%s', d.delivered_time) - strftime('%s', d.pickup_time)) / 60.0, 1) AS trip_mins
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN restaurants r ON o.restaurant_id = r.restaurant_id
LEFT JOIN payments p ON o.order_id = p.order_id
LEFT JOIN deliveries d ON o.order_id = d.order_id
LEFT JOIN delivery_partners dp ON d.partner_id = dp.partner_id
ORDER BY o.order_datetime DESC
LIMIT 12;`,

  query_views: `-- Focus: Querying Pre-Built Analytical Database Views
SELECT * FROM v_top_selling_dishes LIMIT 10;`,

  explain_plan: `-- Focus: Index Execution Plan (B-Tree Index Scan Validation)
EXPLAIN QUERY PLAN
SELECT 
    restaurant_id, 
    COUNT(order_id) AS total_delivered,
    SUM(net_amount) AS revenue
FROM orders
WHERE order_status = 'DELIVERED'
GROUP BY restaurant_id;`
};

let currentSqlResults = null;

function initSqlConsole() {
  const editor = document.getElementById('sql-input');
  const runBtn = document.getElementById('btn-run-sql');
  const clearBtn = document.getElementById('btn-format-sql');
  const exportBtn = document.getElementById('btn-export-csv');

  // Load default query
  editor.value = SQL_PRESETS.top_dishes;

  // Preset sidebar clicks
  document.querySelectorAll('.preset-item').forEach(btn => {
    btn.addEventListener('click', () => {
      const presetKey = btn.getAttribute('data-preset');
      if (SQL_PRESETS[presetKey]) {
        editor.value = SQL_PRESETS[presetKey];
        executeCurrentQuery();
      }
    });
  });

  // Execute query click
  runBtn.addEventListener('click', executeCurrentQuery);

  // Clear click
  clearBtn.addEventListener('click', () => {
    editor.value = '';
    editor.focus();
  });

  // Keyboard shortcut Ctrl+Enter / Cmd+Enter
  editor.addEventListener('keydown', (e) => {
    if ((e.ctrlKey || e.metaKey) && e.key === 'Enter') {
      e.preventDefault();
      executeCurrentQuery();
    }
  });

  // Export CSV
  exportBtn.addEventListener('click', () => {
    if (!currentSqlResults || !currentSqlResults.columns) return;
    exportToCsv('query_results.csv', currentSqlResults.columns, currentSqlResults.rows);
  });
}

async function executeCurrentQuery() {
  const sql = document.getElementById('sql-input').value.trim();
  const statusEl = document.getElementById('sql-status');
  const timeEl = document.getElementById('sql-time');
  const countEl = document.getElementById('sql-rows-count');
  const thead = document.getElementById('thead-sql-results');
  const tbody = document.getElementById('tbody-sql-results');
  const exportBtn = document.getElementById('btn-export-csv');

  if (!sql) {
    statusEl.textContent = 'Empty Query';
    statusEl.className = 'status-error';
    return;
  }

  statusEl.textContent = 'Executing...';
  statusEl.className = 'status-ready';

  try {
    const res = await fetch('/api/query', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ sql })
    });
    const result = await res.json();

    if (!result.success) {
      statusEl.textContent = 'SQL Error';
      statusEl.className = 'status-error';
      timeEl.textContent = '0.00 ms';
      countEl.textContent = '0';
      thead.innerHTML = `<tr><th style="color: #f43f5e;">Execution Error</th></tr>`;
      tbody.innerHTML = `<tr><td style="color: #f87171; font-family: monospace; padding: 1rem;">${escapeHtml(result.error)}</td></tr>`;
      exportBtn.disabled = true;
      currentSqlResults = null;
      return;
    }

    currentSqlResults = result;
    statusEl.textContent = 'Success';
    statusEl.className = 'status-ready';
    timeEl.textContent = `${result.executionTimeMs} ms`;
    countEl.textContent = result.rowCount;
    exportBtn.disabled = false;

    // Render table headers
    thead.innerHTML = `<tr>${result.columns.map(c => `<th>${escapeHtml(c)}</th>`).join('')}</tr>`;

    // Render table rows
    if (result.rows.length === 0) {
      tbody.innerHTML = `<tr><td colspan="${result.columns.length}" class="text-center text-muted">0 rows returned</td></tr>`;
    } else {
      tbody.innerHTML = result.rows.map(row => `
        <tr>
          ${row.map(val => `<td>${val === null ? '<span class="text-muted">NULL</span>' : escapeHtml(String(val))}</td>`).join('')}
        </tr>
      `).join('');
    }
  } catch (err) {
    statusEl.textContent = 'Network/Server Error';
    statusEl.className = 'status-error';
    thead.innerHTML = `<tr><th>Error</th></tr>`;
    tbody.innerHTML = `<tr><td style="color: #f87171;">${err.message}</td></tr>`;
    exportBtn.disabled = true;
  }
}

// ============================================================================
// 7. Table Data Browser
// ============================================================================
let browserState = {
  table: '',
  limit: 50,
  offset: 0,
  total: 0,
  search: ''
};

async function initTableBrowser() {
  const select = document.getElementById('select-browser-table');
  const searchInput = document.getElementById('browser-search-input');
  const refreshBtn = document.getElementById('btn-browser-refresh');
  const prevBtn = document.getElementById('btn-page-prev');
  const nextBtn = document.getElementById('btn-page-next');

  try {
    const res = await fetch('/api/tables');
    const data = await res.json();
    const tables = data.tables || [];

    select.innerHTML = tables.map(t => `
      <option value="${t.name}">[${t.type.toUpperCase()}] ${t.name} (${t.count} rows)</option>
    `).join('');

    if (tables.length > 0) {
      browserState.table = tables[0].name;
      loadTableData();
    }

    select.addEventListener('change', () => {
      browserState.table = select.value;
      browserState.offset = 0;
      browserState.search = '';
      searchInput.value = '';
      loadTableData();
    });

    searchInput.addEventListener('input', debounce((e) => {
      browserState.search = e.target.value;
      browserState.offset = 0;
      loadTableData();
    }, 300));

    refreshBtn.addEventListener('click', loadTableData);

    prevBtn.addEventListener('click', () => {
      if (browserState.offset > 0) {
        browserState.offset -= browserState.limit;
        loadTableData();
      }
    });

    nextBtn.addEventListener('click', () => {
      if (browserState.offset + browserState.limit < browserState.total) {
        browserState.offset += browserState.limit;
        loadTableData();
      }
    });
  } catch (err) {
    console.error('Failed to load table list:', err);
  }
}

async function loadTableData() {
  if (!browserState.table) return;

  const thead = document.getElementById('thead-browser');
  const tbody = document.getElementById('tbody-browser');
  const infoEl = document.getElementById('browser-table-info');
  const pageIndicator = document.getElementById('browser-page-indicator');
  const prevBtn = document.getElementById('btn-page-prev');
  const nextBtn = document.getElementById('btn-page-next');

  tbody.innerHTML = `<tr><td class="text-center"><div class="loading-spinner"></div></td></tr>`;

  try {
    const url = `/api/table/${encodeURIComponent(browserState.table)}?limit=${browserState.limit}&offset=${browserState.offset}&search=${encodeURIComponent(browserState.search)}`;
    const res = await fetch(url);
    const data = await res.json();

    if (data.error) {
      tbody.innerHTML = `<tr><td style="color: #f87171;" class="text-center">${data.error}</td></tr>`;
      return;
    }

    browserState.total = data.total;
    const startRow = data.total === 0 ? 0 : data.offset + 1;
    const endRow = Math.min(data.offset + data.limit, data.total);
    infoEl.textContent = `Showing rows ${startRow} - ${endRow} of ${data.total} in '${browserState.table}'`;

    const currentPage = Math.floor(data.offset / data.limit) + 1;
    const totalPages = Math.max(Math.ceil(data.total / data.limit), 1);
    pageIndicator.textContent = `Page ${currentPage} of ${totalPages}`;

    prevBtn.disabled = data.offset <= 0;
    nextBtn.disabled = endRow >= data.total;

    // Headers
    thead.innerHTML = `<tr>${data.columns.map(c => `<th>${escapeHtml(c)}</th>`).join('')}</tr>`;

    // Rows
    if (data.rows.length === 0) {
      tbody.innerHTML = `<tr><td colspan="${data.columns.length}" class="text-center text-muted">No rows match query.</td></tr>`;
    } else {
      tbody.innerHTML = data.rows.map(row => `
        <tr>
          ${data.columns.map(col => `<td>${row[col] === null ? '<span class="text-muted">NULL</span>' : escapeHtml(String(row[col]))}</td>`).join('')}
        </tr>
      `).join('');
    }
  } catch (err) {
    tbody.innerHTML = `<tr><td class="text-center" style="color: #f87171;">Error loading data: ${err.message}</td></tr>`;
  }
}

// ============================================================================
// 8. Schema & ER Explorer
// ============================================================================
async function loadSchemaExplorer() {
  const container = document.getElementById('schema-details-grid');
  try {
    const res = await fetch('/api/schema');
    const data = await res.json();
    const schema = data.schema || {};

    container.innerHTML = Object.keys(schema).map(tableName => {
      const t = schema[tableName];
      return `
        <div class="schema-detail-card">
          <div class="schema-detail-title">
            <span><strong>${tableName}</strong></span>
            <span class="tag-pill">${t.columns.length} columns</span>
          </div>
          <table class="data-table" style="font-size: 0.78rem;">
            <thead>
              <tr>
                <th>Column</th>
                <th>Type</th>
                <th>Constraint</th>
              </tr>
            </thead>
            <tbody>
              ${t.columns.map(c => `
                <tr>
                  <td>
                    ${c.pk ? '<span class="field-badge pk-badge">PK</span>' : ''}
                    ${t.foreign_keys.some(fk => fk.from === c.name) ? '<span class="field-badge fk-badge">FK</span>' : ''}
                    <strong>${c.name}</strong>
                  </td>
                  <td><span style="color: #a5b4fc;">${c.type || 'TEXT'}</span></td>
                  <td>${c.notnull ? '<span style="color: #fbbf24;">NOT NULL</span>' : '<span class="text-muted">NULL</span>'}</td>
                </tr>
              `).join('')}
            </tbody>
          </table>
          ${t.foreign_keys.length > 0 ? `
            <div style="margin-top: 0.65rem; font-size: 0.72rem; color: var(--text-muted);">
              <strong>Foreign Keys:</strong>
              ${t.foreign_keys.map(fk => `<div>&bull; ${fk.from} &rarr; ${fk.table}(${fk.to})</div>`).join('')}
            </div>
          ` : ''}
        </div>
      `;
    }).join('');
  } catch (err) {
    container.innerHTML = `<p class="text-muted text-center">Error loading schema: ${err.message}</p>`;
  }
}

// ============================================================================
// Utilities
// ============================================================================
function formatNumber(num) {
  if (num === null || num === undefined) return '0.00';
  return Number(num).toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
}

function pad(num) {
  return String(num).padStart(2, '0');
}

function escapeHtml(str) {
  if (!str) return '';
  return String(str)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#039;');
}

function debounce(func, wait) {
  let timeout;
  return function executedFunction(...args) {
    const later = () => {
      clearTimeout(timeout);
      func(...args);
    };
    clearTimeout(timeout);
    timeout = setTimeout(later, wait);
  };
}

function exportToCsv(filename, columns, rows) {
  const csvRows = [];
  csvRows.push(columns.map(c => `"${String(c).replace(/"/g, '""')}"`).join(','));

  rows.forEach(row => {
    csvRows.push(row.map(val => `"${val === null ? '' : String(val).replace(/"/g, '""')}"`).join(','));
  });

  const blob = new Blob([csvRows.join('\n')], { type: 'text/csv;charset=utf-8;' });
  const link = document.createElement('a');
  link.href = URL.createObjectURL(blob);
  link.setAttribute('download', filename);
  document.body.appendChild(link);
  link.click();
  document.body.removeChild(link);
}
