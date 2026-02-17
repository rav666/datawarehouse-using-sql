# 🏛️ Data Warehouse — Medallion Architecture (PostgreSQL)

> A modern data warehouse built with the **Medallion Architecture** (Bronze → Silver → Gold) on **PostgreSQL**, developed and managed using **DataGrip**.

---

## 📋 Overview

Raw data from **ERP** and **CRM** source systems flows through three progressive layers — each adding structure, quality, and business value — ultimately producing a clean **star schema** ready for analytics and reporting.

```
Source Systems (ERP + CRM)
         │
         ▼
┌─────────────────────────────────┐
│  🟤  BRONZE  — Raw Ingestion    │  Full Load · Truncate & Insert · No Transforms
└─────────────────────────────────┘
         │
         ▼
┌─────────────────────────────────┐
│  ⚪  SILVER  — Cleansed Data    │  Full Load · Truncate & Insert · Cleanse · Enrich
└─────────────────────────────────┘
         │
         ▼
┌─────────────────────────────────┐
│  🟡  GOLD   — Star Schema       │  No Load · Integration · Business Logic · Aggregation
└─────────────────────────────────┘
         │
         ▼
   BI Tools / Reporting
```

---

## 🏗️ Architecture Layers

### 🟤 Bronze — Raw Ingestion
The landing zone. Data is loaded **as-is** from source systems with zero transformation.

- Batch processing with **full load** strategy
- **Truncate & Insert** on every run (idempotent)
- No transformations, no business logic, no data modelling
- Direct 1:1 mirror of source data — acts as the system of record

### ⚪ Silver — Cleansed & Enriched
Data quality and standardisation are applied here. Bronze data is refined but not yet aggregated.

- Batch processing with **full load** strategy
- **Truncate & Insert** on every run (idempotent)
- Data **cleansing** — nulls, duplicates, invalid values removed
- **Standardisation** of formats (dates, gender codes, country names)
- **Normalisation** of casing and whitespace
- **Derived columns** computed (e.g. age from birthdate)
- **Data enrichment** by joining related Bronze tables

### 🟡 Gold — Business-Ready Star Schema
The analytical layer. No data is loaded here directly — Gold reads and integrates Silver.

- **No direct loading** — reads exclusively from Silver
- **Data integration** across Silver tables
- **Business logic** applied (sales amounts, customer segmentation)
- **Aggregations** computed where required
- Final output: `dim_customers`, `dim_products`, `fact_sales` in a **star schema**

---

## ⭐ Star Schema

```
           ┌────────────────────────┐
           │     dim_customers      │
           │────────────────────────│
           │ PK  customer_key       │
           │     customer_id        │
           │     customer_number    │
           │     first_number       │
           │     last_name          │
           │     country            │
           │     marital_status     │
           │     gender             │
           │     birthday           │
           │     create_date        │
           └───────────┬────────────┘
                       │ FK
 ┌─────────────────┐   │   ┌──────────────────────┐
 │   dim_products  │   │   │      fact_sales       │
 │─────────────────│   │   │──────────────────────│
 │ PK product_key  │◄──┼───┤ FK  product_key       │
 │    product_id   │   └───┤ FK  customer_key      │
 │    product_name │       │     order_number (PK) │
 │    category_id  │       │     order_date        │
 │    category     │       │     shipping_date     │
 │    subcategory  │       │     due_date          │
 │    maintenance  │       │     sales_amount      │
 │    cost         │       │     quantity          │
 │    product_line │       │     price             │
 │    start_date   │       └──────────────────────┘
 └─────────────────┘
```

---

## 📊 Data Model

### Bronze Tables

| Table | Source | Description |
|---|---|---|
| `erp_loc_a101` | ERP | Customer location and country |
| `erp_cust_az12` | ERP | Customer birthdate and gender |
| `erp_px_cat_g1v2` | ERP | Product category and subcategory |
| `crm_cust_info` | CRM | Customer master data |
| `crm_prd_info` | CRM | Product catalogue |
| `crm_sales_details` | CRM | Sales order line items |
| `crm_sales` | CRM | Sales order headers |

### Silver Tables

| Table | Key Transformations |
|---|---|
| `crm_cust` | Joins `crm_cust_info` + `erp_cust_az12` + `erp_loc_a101`; standardises gender; derives age; normalises country |
| `crm_prd` | Joins `crm_prd_info` + `erp_px_cat_g1v2`; resolves category/subcategory; cleanses lifecycle dates |
| `crm_sales` | Joins `crm_sales_details` + `crm_sales`; validates date logic; standardises numeric types |

### Gold Tables

| Table | Type | Key Columns |
|---|---|---|
| `dim_customers` | Dimension | `customer_key` (PK), `customer_id`, name, country, gender, birthday |
| `dim_products` | Dimension | `product_key` (PK), `product_id`, name, category, subcategory, cost |
| `fact_sales` | Fact | `order_number` (PK), `product_key` (FK), `customer_key` (FK), dates, `sales_amount`, `quantity`, `price` |

---

## ⚙️ Processing Strategy

| Layer | Load Method | Strategy | Pattern |
|---|---|---|---|
| 🟤 Bronze | Batch | Full Load | Truncate & Insert |
| ⚪ Silver | Batch | Full Load | Truncate & Insert |
| 🟡 Gold | — | Integration | Read from Silver |

> **Why Truncate & Insert?** Both Bronze and Silver re-load all rows on every run. This ensures idempotency — re-running a pipeline always produces the same result with no duplicate rows.

---

## 🔧 Transformations Applied in Silver

| Type | Example |
|---|---|
| **Cleansing** | Remove nulls, fix invalid dates, drop malformed rows |
| **Standardisation** | Unify gender codes → `M / F / n.a.` |
| **Normalisation** | `TRIM()` whitespace, consistent `UPPER/LOWER` casing |
| **Derived Columns** | `age = DATE_PART('year', AGE(birthdate))` |
| **Data Enrichment** | Join location table to resolve country on customer record |
| **Type Casting** | Cast string dates to `DATE`, sales figures to `NUMERIC` |
| **Deduplication** | Remove duplicate keys via `ROW_NUMBER() OVER (PARTITION BY ...)` |

---

## 📁 Project Structure

```
data-warehouse/
│
├── scripts/
│   ├── bronze/
│   │   ├── bronze_creating_tables.sql     -- CREATE TABLE statements
│   │   └── bronze_data_loading.sql       -- TRUNCATE + INSERT from source
│   │
│   ├── silver/
│   │   ├── silver_data_loading_cleaning.sql        -- CREATE TABLE statements, Cleanse, transform, load
│   │
│   └── gold/
│       ├── gold_layer.sql          -- Making joins for the fact and dimension table
│
└── README.md
```

---

## 🚀 Getting Started

### Prerequisites
- PostgreSQL 14+
- DataGrip (or any PostgreSQL client / `psql`)
- Access to source ERP and CRM databases

### Execution Order

Run scripts in the following sequence:

```sql
-- 1. Bronze: create tables
\i scripts/bronze/bronze_creating_tables.sql

-- 2. Bronze: load raw data
\i scripts/bronze/bronze_data_loading.sql

-- 3. Silver: create tables
\i scripts/silver/silver_data_loading_cleaning.sql 
-- 4. Gold: create tables
\i scripts/gold/gold_layer.sql   


```

---

## 📐 Naming Conventions

| Object | Pattern | Example |
|---|---|---|
| Bronze table | `<source>_<entity>` | `erp_cust_az12`, `crm_prd_info` |
| Silver table | `crm_<entity>` | `crm_cust`, `crm_prd`, `crm_sales` |
| Gold dimension | `dim_<entity>` | `dim_customers`, `dim_products` |
| Gold fact | `fact_<process>` | `fact_sales` |
| Surrogate key | `<entity>_key` | `customer_key`, `product_key` |
| Natural / source key | `<entity>_id` | `customer_id`, `product_id` |

---

## 🛠️ Tech Stack

| Component | Technology |
|---|---|
| Database | PostgreSQL 14+ |
| IDE | JetBrains DataGrip |
| Architecture | Medallion Architecture |
| Schema Design | Star Schema |
| ETL Pattern | Batch · Full Load · Truncate & Insert |
| Source Systems | ERP, CRM |
