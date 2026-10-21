# Entity Relationship (ER) & Relational Schema Documentation

## 1. Conceptual Design & Entities

The **Food Delivery & Restaurant Analytics Database** manages the complete operational workflow of a modern food delivery ecosystem (similar to Swiggy, Zomato, or DoorDash).

```mermaid
erDiagram
    RESTAURANTS ||--o{ MENU_CATEGORIES : organizes
    RESTAURANTS ||--o{ MENU_ITEMS : offers
    MENU_CATEGORIES ||--o{ MENU_ITEMS : categorizes
    RESTAURANTS ||--o{ ORDERS : receives
    CUSTOMERS ||--o{ ORDERS : places
    ORDERS ||--|{ ORDER_ITEMS : contains
    MENU_ITEMS ||--o{ ORDER_ITEMS : included_in
    ORDERS ||--|| PAYMENTS : settled_by
    ORDERS ||--o| DELIVERIES : fulfilled_by
    DELIVERY_PARTNERS ||--o{ DELIVERIES : executes
    CUSTOMERS ||--o{ REVIEWS : submits
    ORDERS ||--o| REVIEWS : rated_in
    RESTAURANTS ||--o{ REVIEWS : evaluated_by

    RESTAURANTS {
        int restaurant_id PK
        string name
        string cuisine_type
        string address
        string city
        string phone UK
        string email UK
        decimal rating
        decimal commission_rate
        boolean is_active
        timestamp created_at
    }

    MENU_CATEGORIES {
        int category_id PK
        int restaurant_id FK
        string category_name
        text description
    }

    MENU_ITEMS {
        int item_id PK
        int restaurant_id FK
        int category_id FK
        string item_name
        decimal price
        boolean is_veg
        boolean is_available
        int prep_time_minutes
    }

    CUSTOMERS {
        int customer_id PK
        string first_name
        string last_name
        string email UK
        string phone UK
        string address
        string city
        int loyalty_points
        timestamp joined_at
    }

    DELIVERY_PARTNERS {
        int partner_id PK
        string full_name
        string phone UK
        string vehicle_type
        decimal rating
        boolean is_available
        int total_deliveries
        timestamp joined_at
    }

    ORDERS {
        int order_id PK
        int customer_id FK
        int restaurant_id FK
        string order_status
        timestamp order_datetime
        decimal total_amount
        decimal discount_amount
        decimal delivery_fee
        decimal net_amount
        string delivery_address
    }

    ORDER_ITEMS {
        int order_item_id PK
        int order_id FK
        int item_id FK
        int quantity
        decimal unit_price
        decimal subtotal
    }

    PAYMENTS {
        int payment_id PK
        int order_id FK "UK"
        string payment_method
        string payment_status
        string transaction_ref UK
        decimal amount
        timestamp paid_at
    }

    DELIVERIES {
        int delivery_id PK
        int order_id FK "UK"
        int partner_id FK
        timestamp pickup_time
        timestamp delivered_time
        string delivery_status
        decimal distance_km
        decimal partner_payout
    }

    REVIEWS {
        int review_id PK
        int order_id FK "UK"
        int customer_id FK
        int restaurant_id FK
        int restaurant_rating
        int delivery_rating
        text review_text
        timestamp review_date
    }
```

---

## 2. Relational Mapping & Cardinalities

| Relationship | Cardinality | Parent Table | Child Table | Foreign Key | Delete Action |
|:---|:---:|:---|:---|:---|:---|
| Restaurant to Menu Categories | `1 : N` | `restaurants` | `menu_categories` | `restaurant_id` | `CASCADE` |
| Restaurant to Menu Items | `1 : N` | `restaurants` | `menu_items` | `restaurant_id` | `CASCADE` |
| Menu Category to Menu Items | `1 : N` | `menu_categories` | `menu_items` | `category_id` | `RESTRICT` |
| Customer to Orders | `1 : N` | `customers` | `orders` | `customer_id` | `RESTRICT` |
| Restaurant to Orders | `1 : N` | `restaurants` | `orders` | `restaurant_id` | `RESTRICT` |
| Orders to Order Items | `1 : N` | `orders` | `order_items` | `order_id` | `CASCADE` |
| Menu Items to Order Items | `1 : N` | `menu_items` | `order_items` | `item_id` | `RESTRICT` |
| Orders to Payments | `1 : 1` | `orders` | `payments` | `order_id` | `CASCADE` |
| Orders to Deliveries | `1 : 1` | `orders` | `deliveries` | `order_id` | `CASCADE` |
| Delivery Partners to Deliveries | `1 : N` | `delivery_partners` | `deliveries` | `partner_id` | `RESTRICT` |
| Orders to Reviews | `1 : 1` | `orders` | `reviews` | `order_id` | `CASCADE` |

---

## 3. Database Normalization (Up to 3NF & BCNF)

### First Normal Form (1NF)
- All attribute domains contain strictly **atomic, indivisible values** (e.g., customer names are split into `first_name` and `last_name`; items are stored in individual rows in `order_items` rather than comma-separated lists in `orders`).
- Each table defines an explicit unique **Primary Key**.
- No repeating groups.

### Second Normal Form (2NF)
- The schema is in 1NF.
- Every non-prime attribute is **fully functionally dependent** on the primary key:
  - In `order_items`, the candidate key is `(order_id, item_id)`. The non-key attributes `quantity`, `unit_price`, and `subtotal` depend on the composite pair.
  - Restaurant metadata (like restaurant rating and address) is separated into `restaurants` rather than duplicated in `orders` or `menu_items`.

### Third Normal Form (3NF)
- The schema is in 2NF.
- **No transitive dependencies** ($X \to Y$ and $Y \to Z$ where $Z$ is a non-prime attribute):
  - In `orders`, customer address is explicitly tracked as `delivery_address` at the time of delivery (snapshot pattern), while persistent customer attributes (`email`, `phone`, `loyalty_points`) reside exclusively in `customers`.
  - In `order_items`, `unit_price` preserves historical transaction pricing even if `menu_items.price` changes in the future.
