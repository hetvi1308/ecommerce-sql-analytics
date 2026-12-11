# E-Commerce Sales & Customer Analytics

## Problem statement
Online stores collect a lot of order data but can't easily see what sells, who comes back, or how often items are returned.

**Target users:** store owner, sales and marketing team
**Objectives:** monthly revenue, top products, repeat customers, average order value, return rate
**Scope:** MySQL database with synthetic data and a Streamlit dashboard. No real payments or live website.

## Tools
MySQL 8.4, MySQL Workbench, Python, Streamlit, pandas, Plotly

## ER diagram
```mermaid
erDiagram
    CATEGORIES ||--o{ PRODUCTS : has
    CUSTOMERS ||--o{ ORDERS : places
    ORDERS ||--o{ ORDER_ITEMS : contains
    PRODUCTS ||--o{ ORDER_ITEMS : appears_in
    ORDERS ||--o{ PAYMENTS : paid_by
    ORDER_ITEMS ||--o{ RETURNS : returned_as
    CUSTOMERS {
        int customer_id PK
        varchar name
        varchar email UK
        varchar city
        date signup_date
        varchar phone
    }
    CATEGORIES {
        int category_id PK
        varchar category_name UK
    }
    PRODUCTS {
        int product_id PK
        int category_id FK
        varchar name
        decimal price
    }
    ORDERS {
        int order_id PK
        int customer_id FK
        datetime order_date
        enum status
    }
    ORDER_ITEMS {
        int order_item_id PK
        int order_id FK
        int product_id FK
        int quantity
        decimal unit_price
    }
    PAYMENTS {
        int payment_id PK
        int order_id FK
        decimal amount
        enum method
        enum status
        datetime paid_at
    }
    RETURNS {
        int return_id PK
        int order_item_id FK
        int quantity
        varchar reason
        date return_date
    }
```

## Design notes
- 7 tables with primary keys, foreign keys, UNIQUE, NOT NULL and CHECK constraints.
- Normalized: categories are stored separately from products, and order lines separately from orders.
- `order_items.unit_price` keeps the price at the time of sale.
- `payments.amount` stores the amount charged, even though it can be calculated from order lines.

## Data
Synthetic data generated with SQL (`data.sql`). No real people. Missing city values are replaced with "Unknown". Duplicate emails are blocked by a UNIQUE constraint.

## How to run
1. Start MySQL.
2. In Workbench, run `schema.sql` (this drops and recreates the `ecommerce` database), then `data.sql`.
3. Run `queries.sql` for the analysis and `testing.sql` block by block for the tests.
4. In Terminal, inside the project folder:
```
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
streamlit run app.py
```

## Testing
Valid insert, update and delete; duplicate, NULL, negative price, invalid foreign key and zero quantity checks; transaction rollback; index comparison with EXPLAIN.

## Limitations
- Returned quantity is not checked against purchased quantity (a trigger could do this).
- Revenue counts delivered orders only and does not subtract returns.
- The data is synthetic, so the trends are not real business insights.
