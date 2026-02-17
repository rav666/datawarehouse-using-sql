CREATE SCHEMA IF NOT EXISTS silver;
CREATE OR REPLACE PROCEDURE silver.build_silver_layer()
    LANGUAGE plpgsql
AS
$$
BEGIN

    -- ================= CUSTOMER =================
    DROP TABLE IF EXISTS silver.crm_cust;

    CREATE TABLE silver.crm_cust
    (
        cst_id             TEXT,
        cst_key            TEXT,
        cst_firstname      TEXT,
        cst_lastname       TEXT,
        cst_marital_status TEXT,
        cst_gndr           TEXT,
        cst_create_date    TEXT,
        created_at         TIMESTAMPTZ
    );

    INSERT INTO silver.crm_cust
    SELECT cst_id,
           cst_key,
           TRIM(cst_firstname),
           TRIM(cst_lastname),
           CASE
               WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single'
               WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'Married'
               ELSE 'n/a'
               END,
           CASE
               WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female'
               WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
               ELSE 'n/a'
               END,
           cst_create_date,
           created_at
    FROM (SELECT *,
                 ROW_NUMBER() OVER (
                     PARTITION BY cst_id
                     ORDER BY cst_create_date DESC
                     ) AS flag_last
          FROM warehouse.crm_cust_info) t
    WHERE flag_last = 1;

    RAISE NOTICE 'CRM Customer cleaned';


-- ================= PRODUCT =================
    DROP TABLE IF EXISTS silver.crm_prd;

    CREATE TABLE silver.crm_prd
    (
        prd_id       INTEGER,
        cat_id       TEXT,
        prd_key      TEXT,
        prd_nm       TEXT,
        prd_cost     INT,
        prd_line     TEXT,
        prd_start_dt DATE,
        prd_end_dt   DATE,
        created_at   TIMESTAMPTZ
    );

    INSERT INTO silver.crm_prd
    SELECT prd_id::int,
           REPLACE(SUBSTR(prd_key, 1, 5), '-', '_'),
           SUBSTR(prd_key, 7),
           prd_nm,
           COALESCE(prd_cost::int, 0),
           CASE UPPER(TRIM(prd_line))
               WHEN 'M' THEN 'Mountain'
               WHEN 'R' THEN 'Road'
               WHEN 'S' THEN 'Other Sales'
               WHEN 'T' THEN 'Touring'
               ELSE 'n/a'
               END as prd_line,
           prd_start_dt,
           prd_end_dt,
           now()   as created_at
    FROM warehouse.crm_prd_info;

    RAISE NOTICE 'CRM Product cleaned';


    DROP TABLE IF EXISTS silver.crm_sales;

    CREATE TABLE silver.crm_sales
    (
        sls_ord_num  TEXT,
        sls_prd_key  TEXT,
        sls_cust_id  INTEGER,
        sls_order_dt DATE,
        sls_ship_dt  DATE,
        sls_due_dt   DATE,
        sls_sales    NUMERIC(12, 2),
        sls_quantity INTEGER,
        sls_price    NUMERIC(10, 2),
        created_at   TIMESTAMPTZ
    );

    INSERT INTO silver.crm_sales
    SELECT sls_ord_num,
           sls_prd_key,
           sls_cust_id::int,

           CASE
               WHEN length(sls_order_dt::text) = 8
                   THEN TO_DATE(sls_order_dt::text, 'YYYYMMDD')
               END,

           CASE
               WHEN length(sls_ship_dt::text) = 8
                   THEN TO_DATE(sls_ship_dt::text, 'YYYYMMDD')
               END,

           CASE
               WHEN length(sls_due_dt::text) = 8
                   THEN TO_DATE(sls_due_dt::text, 'YYYYMMDD')
               END,

           CASE
               WHEN sls_sales IS NULL
                   OR sls_sales <= 0
                   OR sls_sales != sls_quantity * abs(sls_price)
                   THEN sls_quantity * abs(sls_price)
               ELSE sls_sales
               END,

           CASE
               WHEN sls_price IS NULL OR sls_price <= 0
                   THEN sls_sales / NULLIF(sls_quantity, 0)
               ELSE sls_price
               END,

           sls_quantity,
           created_at
    FROM warehouse.crm_sales_details;

    RAISE NOTICE 'CRM Sales cleaned';

----ERP LOC =
    DROP TABLE IF EXISTS silver.erp_loc_a101;

    CREATE TABLE silver.erp_loc_a101
    (
        cid        TEXT,
        cntry      TEXT,
        created_at TIMESTAMPTZ
    );

    INSERT INTO silver.erp_loc_a101
    SELECT REPLACE(cid, '-', ''),
           CASE
               WHEN TRIM(cntry) = 'DE' THEN 'Germany'
               WHEN TRIM(cntry) IN ('US', 'USA') THEN 'United States'
               WHEN TRIM(cntry) = '' OR cntry IS NULL THEN 'n/a'
               ELSE TRIM(cntry)
               END,
           created_at
    FROM warehouse.erp_loc_a101;

    RAISE NOTICE 'ERP Location cleaned';


-- ================= ERP CUSTOMER =================
    DROP TABLE IF EXISTS silver.erp_cust_az12;

    CREATE TABLE silver.erp_cust_az12
    (
        cid        TEXT,
        bdate      DATE,
        gen        TEXT,
        created_at TIMESTAMPTZ
    );

    INSERT INTO silver.erp_cust_az12
    SELECT CASE
               WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4)
               ELSE cid END,
           CASE
               WHEN bdate IS NOT NULL
                   AND bdate <= CURRENT_DATE
                   THEN bdate
               END,

           CASE
               WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE') THEN 'Female'
               WHEN UPPER(TRIM(gen)) IN ('M', 'MALE') THEN 'Male'
               ELSE 'n/a'
               END,
           created_at
    FROM warehouse.erp_cust_az12;

    RAISE NOTICE ' ERP Customer cleaned';


-- ================= PX CATEGORY =================
    DROP TABLE IF EXISTS silver.erp_px_cat_g1v2;

    CREATE TABLE silver.erp_px_cat_g1v2
    (
        id          TEXT,
        cat         TEXT,
        subcat      TEXT,
        maintenance TEXT,
        created_at  TIMESTAMPTZ
    );

    INSERT INTO silver.erp_px_cat_g1v2
    SELECT id, cat, subcat, maintenance, created_at
    FROM warehouse.erp_px_cat_g1v2;

    RAISE NOTICE 'ERP PX Category cleaned';


    RAISE NOTICE 'Silver Layer Build Completed Successfully';

END;
$$;
CALL silver.build_silver_layer();
