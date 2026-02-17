CREATE OR REPLACE PROCEDURE warehouse.load_bronze_layer()
    LANGUAGE plpgsql
AS
$$
BEGIN

    -------------------------------------------------------------------
    -- CRM CUSTOMER INFO
    -------------------------------------------------------------------
    TRUNCATE TABLE warehouse.crm_cust_info;

    COPY warehouse.crm_cust_info (
                                  cst_id,
                                  cst_key,
                                  cst_firstname,
                                  cst_lastname,
                                  cst_marital_status,
                                  cst_gndr,
                                  cst_create_date
        )
        FROM '/Users/mac/DataGripProjects/datawarehouse/data/raw/cust_info.csv'
        WITH (FORMAT csv, HEADER true);

    RAISE NOTICE '✔ CRM Customer loaded';


    -------------------------------------------------------------------
    -- CRM PRODUCT INFO
    -------------------------------------------------------------------
    TRUNCATE TABLE warehouse.crm_prd_info;

    COPY warehouse.crm_prd_info (
                                 prd_id,
                                 prd_key,
                                 prd_nm,
                                 prd_cost,
                                 prd_line,
                                 prd_start_dt,
                                 prd_end_dt
        )
        FROM '/Users/mac/DataGripProjects/datawarehouse/data/raw/prd_info.csv'
        WITH (FORMAT csv, HEADER true);

    RAISE NOTICE '✔ CRM Product loaded';


    -------------------------------------------------------------------
    -- CRM SALES INFO
    -------------------------------------------------------------------
    TRUNCATE TABLE warehouse.crm_sales_details;

    copy warehouse.crm_sales_details (
                                      sls_ord_num,
                                      sls_prd_key,
                                      sls_cust_id,
                                      sls_order_dt,
                                      sls_ship_dt,
                                      sls_due_dt,
                                      sls_sales,
                                      sls_quantity,
                                      sls_price
        )
        FROM '/Users/mac/DataGripProjects/datawarehouse/data/raw/sales_details (1).csv'
        WITH (FORMAT csv, HEADER true);

    RAISE NOTICE '✔ CRM Sales loaded';


    -------------------------------------------------------------------
    -- ERP LOCATION
    -------------------------------------------------------------------
    TRUNCATE TABLE warehouse.erp_loc_a101;

    COPY warehouse.erp_loc_a101 (
                                 cid,
                                 cntry
        )
        FROM '/Users/mac/DataGripProjects/datawarehouse/data/raw/LOC_A101.csv'
        WITH (FORMAT csv, HEADER true);

    RAISE NOTICE '✔ ERP Location loaded';


    -------------------------------------------------------------------
    -- ERP CUSTOMER
    -------------------------------------------------------------------
    TRUNCATE TABLE warehouse.erp_cust_az12;

    COPY warehouse.erp_cust_az12 (
                                  cid,
                                  bdate,
                                  gen
        )
        FROM '/Users/mac/DataGripProjects/datawarehouse/data/raw/CUST_AZ12.csv'
        WITH (FORMAT csv, HEADER true);

    RAISE NOTICE '✔ ERP Customer loaded';


    -------------------------------------------------------------------
    -- ERP PRODUCT CATEGORY
    -------------------------------------------------------------------
    TRUNCATE TABLE warehouse.erp_px_cat_g1v2;

    COPY warehouse.erp_px_cat_g1v2 (
                                    id,
                                    cat,
                                    subcat,
                                    maintenance
        )
        FROM '/Users/mac/DataGripProjects/datawarehouse/data/raw/PX_CAT_G1V2.csv'
        WITH (FORMAT csv, HEADER true);

    RAISE NOTICE '✔ ERP Product Category loaded';


    RAISE NOTICE '🎉 Bronze Layer Load Completed Successfully';

END;
$$;


CALL warehouse.load_bronze_layer();
