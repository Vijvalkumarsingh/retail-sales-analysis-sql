# 🛒 Retail Sales Analysis Using SQL

A beginner-to-intermediate SQL portfolio project demonstrating real-world retail data analysis using MySQL. Built to showcase core analytical SQL skills across a realistic 6-table relational database with 750 transactions spanning two years.

---

## 📁 Project Structure

```
retail-sales-analysis-sql/
│
├── README.md
├── docs/
│   └── erd.mermaid
├── sql/
│   ├── 01_schema.sql
│   ├── 02_sample_data.sql
│   ├── 03_joins.sql
│   ├── 04_aggregate_functions.sql
│   ├── 05_cte_queries.sql
│   └── 06_window_functions.sql
```

---

## 🛠️ Tech Stack

- **Database:** MySQL 8.0
- **Tool:** MySQL Workbench
- **Version Control:** Git & GitHub

---

## 🗃️ Database Schema

Six-table star schema: one fact table (`sales`) surrounded by five dimension tables.

| Table | Description |
|---|---|
| `customers` | 60 customers with location and signup date |
| `categories` | 5 product categories |
| `products` | 28 products with price and cost |
| `stores` | 5 stores across 4 US regions |
| `employees` | 15 employees, 3 per store |
| `sales` | 750 transactions across 2023–2024 |

> **Revenue** is not stored — it is always calculated as `quantity × unit_price × (1 - discount_pct/100)` at query time, forcing every revenue analysis to involve a JOIN.

---

## 📊 Entity Relationship Diagram

```mermaid
erDiagram
    CATEGORIES ||--o{ PRODUCTS : "groups"
    STORES ||--o{ EMPLOYEES : "employs"
    CUSTOMERS ||--o{ SALES : "makes"
    PRODUCTS ||--o{ SALES : "appears in"
    STORES ||--o{ SALES : "location of"
    EMPLOYEES ||--o{ SALES : "processes"

    CUSTOMERS {
        int customer_id PK
        varchar first_name
        varchar last_name
        varchar gender
        int age
        varchar city
        varchar state
        date signup_date
    }
    CATEGORIES {
        int category_id PK
        varchar category_name
    }
    PRODUCTS {
        int product_id PK
        varchar product_name
        int category_id FK
        decimal unit_price
        decimal unit_cost
    }
    STORES {
        int store_id PK
        varchar store_name
        varchar city
        varchar region
    }
    EMPLOYEES {
        int employee_id PK
        varchar employee_name
        int store_id FK
        date hire_date
    }
    SALES {
        int sale_id PK
        date sale_date
        int customer_id FK
        int product_id FK
        int store_id FK
        int employee_id FK
        int quantity
        decimal discount_pct
    }
```

---

## 🔍 SQL Skills Demonstrated

### 1. SQL Joins (`03_joins.sql`)

**Q1 — Master JOIN across all 6 tables**
Pulled every sale with customer name, product, category, store city, employee and calculated revenue in one query using 5 JOINs.

**Q2 — Customers with no purchases (LEFT JOIN + NULL filter)**
Result: All 60 customers have purchase history. No inactive customers found — no re-engagement campaign needed.

**Q3 — Employees selling across multiple categories**
Result: 14 of 15 employees sold across all 5 categories. James Carter (Southpark Center) covered 4 — the only specialist in the team.

---

### 2. Aggregate Functions (`04_aggregate_functions.sql`)

**Q4 — Revenue, units and transactions by store**

| Store | Region | Transactions | Units Sold | Total Revenue | Avg Order Value |
|---|---|---|---|---|---|
| North Plaza | Midwest | 170 | 363 | $17,614 | $103.61 |
| Downtown Flagship | Midwest | 139 | 321 | $17,412 | $125.27 |
| Eastgate Outlet | Northeast | 152 | 303 | $16,938 | $111.44 |
| Southpark Center | South | 150 | 311 | $14,485 | $96.57 |
| Westside Mall | West | 139 | 301 | $14,281 | $102.74 |

> **Insight:** North Plaza leads in total revenue, but Downtown Flagship has the highest average order value ($125) despite fewer transactions — customers there buy premium products.

**Q5 — Top 5 products by revenue**

| Product | Category | Units Sold | Revenue |
|---|---|---|---|
| Smart Watch | Electronics | 97 | $12,303 |
| Air Purifier | Home & Kitchen | 93 | $10,583 |
| Running Shoes | Clothing | 97 | $7,391 |
| Coffee Maker | Home & Kitchen | 109 | $7,310 |
| Electric Shaver | Beauty | 107 | $5,096 |

> **Insight:** Smart Watch generates nearly double the revenue of the #2 product despite equal units sold — price point is the differentiator.

**Q6 — Top 10 customers by lifetime spend**

Top customer James Garcia (Phoenix, AZ) spent $2,961 across 21 orders. Dallas, TX appears 4 times in the top 10 — a key untapped market for store expansion.

---

### 3. CTEs (`05_cte_queries.sql`)

**Q7 — Monthly store rankings using CTE + RANK()**
No single store dominates every month — store rankings rotate across 2023–2024, indicating healthy competition with no structural advantage for any location.

**Q8 — Categories vs company average revenue**

| Category | Revenue | Avg | Flag |
|---|---|---|---|
| Home & Kitchen | $26,161 | $16,146 | ✅ Above Average |
| Electronics | $19,842 | $16,146 | ✅ Above Average |
| Clothing | $15,429 | $16,146 | ❌ Below Average |
| Sports & Outdoors | $10,772 | $16,146 | ❌ Below Average |
| Beauty | $8,524 | $16,146 | ❌ Below Average |

> **Insight:** Only 2 of 5 categories beat the average. Beauty and Sports & Outdoors together account for under 24% of revenue — candidates for promotion or product review.

**Q9 — VIP customer segmentation using NTILE()**

| Tier | Customers | Spend Range |
|---|---|---|
| ⭐ VIP (top 10%) | 6 | $2,090 – $2,961 |
| 🔵 Medium | 12 | $1,562 – $2,056 |
| ⚪ Low | 42 | Under $1,562 |

---

### 4. Window Functions (`06_window_functions.sql`)

**Q10 — Cumulative running total per store**
Used `SUM() OVER (PARTITION BY store_id ORDER BY sale_date ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)` to track each store's revenue growth day by day across the full two-year period.

**Q11 — Month-over-month growth % using LAG()**

Key findings:
- **October 2023: +67%** — largest single-month spike in the dataset
- **November 2023: -48%** — sharp post-promotion correction
- **August 2024: +14.8%** — strongest recent growth

**Q12 — Product rankings within categories using RANK() and DENSE_RANK()**

Top product per category:
- Electronics → Smart Watch ($12,303)
- Home & Kitchen → Air Purifier ($10,583)
- Clothing → Running Shoes ($7,391)
- Beauty → Electric Shaver ($5,096)
- Sports & Outdoors → Adjustable Dumbbell Set

---

## 🚀 How to Run This Project

1. Install MySQL 8.0 and MySQL Workbench
2. Open Workbench and connect to your local instance
3. Run `sql/01_schema.sql` — creates the database and all 6 tables
4. Run `sql/02_sample_data.sql` — loads all records
5. Run any query file in the `sql/` folder to explore the analysis

```sql
-- Quick verify after loading data
USE retail_sales_db;
SELECT COUNT(*) FROM sales;   -- should return 750
```

---

## 💡 Key Business Insights

- **North Plaza** is the top-revenue store but **Downtown Flagship** customers spend more per transaction
- **Smart Watch** alone accounts for ~15% of total company revenue
- **Home & Kitchen and Electronics** are the only above-average categories — the other three need strategic attention
- **Dallas, TX** has 4 customers in the top 10 spenders — a strong case for a new store location
- **October 2023** was the best month (+67% MoM) — worth investigating what drove it (promotion, seasonality, new product?)
- **6 VIP customers** drive outsized value and should be prioritised for loyalty programmes

---

## 👤 Author

Built as a portfolio project to demonstrate SQL proficiency for data analyst roles.

**Skills demonstrated:** SQL Joins · Aggregate Functions · CTEs · Window Functions · Business Analysis · MySQL · Data Modelling

---

## 🐍 Python Integration (`python/retail_analysis.py`)

Connected MySQL database to Python using `mysql-connector-python` and `pandas` to pull live data and generate professional visualisations.

**Libraries used:**
- `mysql-connector-python` — connects Python to MySQL
- `pandas` — loads SQL query results into DataFrames
- `matplotlib` — generates charts from live data

---

## 📈 Charts Generated

### Chart 1 — Total Revenue by Store
![Store Revenue](python/store_revenue.png)

North Plaza leads with $17,614. Downtown Flagship has the highest average order value despite fewer transactions.

---

### Chart 2 — Top 5 Products by Revenue
![Top Products](python/top_products.png)

Smart Watch dominates at $12,303 — nearly double the #2 product. High price point drives revenue despite equal units sold.

---

### Chart 3 — Revenue Share by Category
![Category Pie](python/category_revenue_pie.png)

Home & Kitchen and Electronics together account for over 56% of total revenue. Beauty is the smallest slice at under 11%.

---

### Chart 4 — Monthly Revenue Trend (2023–2024)
![Monthly Trend](python/monthly_trend.png)

October 2023 was the strongest month (+67% MoM). November dropped sharply — classic post-promotion correction. August 2024 shows recovery at +14.8%.

---

## 🗂️ Advanced SQL Features

### Stored Procedures (`07_stored_procedures.sql`)

| Procedure | Usage |
|---|---|
| `get_store_revenue()` | Revenue report for all stores |
| `get_sales_by_category('Electronics')` | Sales breakdown by category |
| `get_customer_report('Dallas')` | Customer report by city with tier |

### Views (`08_views.sql`)

| View | Description |
|---|---|
| `vw_sales_detail` | All 6 tables joined — queryable like a table |
| `vw_store_performance` | Store revenue and transaction summary |
| `vw_customer_value` | Customer lifetime spend with VIP/Medium/Low tier |

### Triggers (`09_triggers.sql`)

| Trigger | Type | Purpose |
|---|---|---|
| `after_sale_insert` | AFTER INSERT | Auto logs every new sale to audit table |
| `before_sale_insert` | BEFORE INSERT | Blocks discounts over 50% |

---

## 🛠️ Full Tech Stack

- **Database:** MySQL 8.0
- **Query Tool:** MySQL Workbench
- **Language:** Python 3
- **Libraries:** mysql-connector-python, pandas, matplotlib
- **Version Control:** Git & GitHub

---

## 📁 Complete Project Structure

```
retail-sales-analysis-sql/
├── README.md
├── sql/
│   ├── 01_schema.sql
│   ├── 02_sample_data.sql
│   ├── 03_joins.sql
│   ├── 04_aggregate_functions.sql
│   ├── 05_cte_queries.sql
│   ├── 06_window_functions.sql
│   ├── 07_stored_procedures.sql
│   ├── 08_views.sql
│   └── 09_triggers.sql
└── python/
    ├── retail_analysis.py
    ├── store_revenue.png
    ├── top_products.png
    ├── category_revenue_pie.png
    └── monthly_trend.png
```
