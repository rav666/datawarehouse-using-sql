-- Make sure schema exists
CREATE SCHEMA IF NOT EXISTS warehouse;

-----------------------------------------------------------------------
-- CRM CUSTOMER INFO
-----------------------------------------------------------------------
DROP TABLE IF EXISTS warehouse.crm_cust_info;

CREATE TABLE warehouse.crm_cust_info
(
    cst_id             INTEGER,
    cst_key            VARCHAR(50),
    cst_firstname      VARCHAR(50),
    cst_lastname       VARCHAR(50),
    cst_marital_status VARCHAR(50),
    cst_gndr           VARCHAR(50),
    cst_create_date    DATE,
    created_at         TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-----------------------------------------------------------------------
-- CRM PRODUCT INFO
-----------------------------------------------------------------------
DROP TABLE IF EXISTS warehouse.crm_prd_info;

CREATE TABLE warehouse.crm_prd_info
(
    prd_id       INTEGER,
    prd_key      VARCHAR(50),
    prd_nm       VARCHAR(50),
    prd_cost     INTEGER,
    prd_line     VARCHAR(50),
    prd_start_dt TIMESTAMP,
    prd_end_dt   TIMESTAMP,
    created_at   TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-----------------------------------------------------------------------
-- CRM SALES DETAILS
-----------------------------------------------------------------------
DROP TABLE IF EXISTS warehouse.crm_sales_details;

CREATE TABLE warehouse.crm_sales_details
(
    sls_ord_num  VARCHAR(50),
    sls_prd_key  VARCHAR(50),
    sls_cust_id  INTEGER,
    sls_order_dt INT,
    sls_ship_dt  INT,
    sls_due_dt   INT,
    sls_sales    INTEGER,
    sls_quantity INTEGER,
    sls_price    INTEGER,
    created_at   TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-----------------------------------------------------------------------
-- ERP LOCATION
-----------------------------------------------------------------------
DROP TABLE IF EXISTS warehouse.erp_loc_a101;

CREATE TABLE warehouse.erp_loc_a101
(
    cid        VARCHAR(50),
    cntry      VARCHAR(50),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-----------------------------------------------------------------------
-- ERP CUSTOMER
-----------------------------------------------------------------------
DROP TABLE IF EXISTS warehouse.erp_cust_az12;

CREATE TABLE warehouse.erp_cust_az12
(
    cid        VARCHAR(50),
    bdate      DATE,
    gen        VARCHAR(50),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-----------------------------------------------------------------------
-- ERP PRODUCT CATEGORY
-----------------------------------------------------------------------
DROP TABLE IF EXISTS warehouse.erp_px_cat_g1v2;

CREATE TABLE warehouse.erp_px_cat_g1v2
(
    id          VARCHAR(50),
    cat         VARCHAR(50),
    subcat      VARCHAR(50),
    maintenance VARCHAR(50),
    created_at  TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);






