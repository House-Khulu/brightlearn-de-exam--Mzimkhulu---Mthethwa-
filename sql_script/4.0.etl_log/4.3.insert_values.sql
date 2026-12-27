
/*==============================================
- Insert values into config_ssis_package table
==============================================*/
USE [etl_log_db];
GO

--------------------------
-- SAFE RERUN INSERT QUERY
--------------------------
INSERT INTO [etl_log_db].[dbo].[config_ssis_package]
(
    [package_name],
    [order],
    [active]
)
SELECT
    source.package_name,
    source.package_order,
    source.active
FROM
(
    VALUES
        ('0.1.load_raw_data_into_stg_db.dtsx', 1, 1),
        ('0.2.create_load_stg_dim_customer.dtsx', 2, 1),
        ('0.3.create_load_stg_dim_product.dtsx', 3, 1),
        ('0.4.create_load_stg_dim_cashier.dtsx', 4, 1),
        ('0.5.create_load_stg_dim_store.dtsx', 5, 1),
        ('0.6.create_load_stg_dim_payment_method.dtsx', 6, 1),
        ('1.1.create_load_clean_dim_customer.dtsx', 7, 1),
        ('1.2.create_load_clean_dim_product.dtsx', 8, 1),
        ('1.3.create_load_clean_dim_cashier.dtsx', 9, 1),
        ('1.4.create_load_clean_dim_store.dtsx', 10, 1),
        ('1.5.create_load_clean_dim_payment_method.dtsx', 11, 1),
        ('2.1.create_load_dwh_dim_date.dtsx', 12, 1),
        ('2.2.create_load_dwh_dim_loyalty_tier.dtsx', 13, 1),
        ('2.3.create_load_dwh_dim_province.dtsx', 14, 1),
        ('2.4.create_load_dwh_dim_city.dtsx', 15, 1),
        ('2.5.create_load_dwh_dim_email.dtsx', 16, 1),
        ('2.6.create_load_dwh_dim_customer.dtsx', 17, 1),
        ('2.7.create_load_dwh_dim_cashier.dtsx', 18, 1),
        ('2.8.create_load_dwh_dim_store.dtsx', 19, 1),
        ('2.9.create_load_dwh_dim_payment_method.dtsx', 20, 1),
        ('2.10.create_load_dwh_dim_category.dtsx', 21, 1),
        ('2.11.create_load_dwh_dim_sub_category.dtsx', 22, 1),
        ('2.12.create_load_dwh_dim_supplier.dtsx', 23, 1),
        ('2.13.create_load_dwh_dim_product.dtsx', 24, 1),
        ('2.14.create_load_fact_sales.dtsx', 25, 1)

) AS source (package_name, package_order, active)
WHERE NOT EXISTS
(
    SELECT 1
    FROM [etl_log_db].[dbo].[config_ssis_package] AS target
    WHERE target.package_name = source.package_name
);


/*============================================================
- NOTE: These queries are used on the EXECUTE SQL TASK ON SSIS
-Insert values into log_table for package started
==============================================================*/
USE [etl_log_db];
GO

INSERT INTO [etl_log_db].[dbo].[log_table]
SELECT 'package_name', 'package_started', GETDATE()


-----------------------------------------------------------------------------------
-- This inserts records from the MASTER ETL that orchestrates the THREE SUB-MASTERS
-- It will insert records when the ELT STARTS
-----------------------------------------------------------------------------------
INSERT INTO [etl_log_db].[dbo].[log_table]
(
    package_name,
    step,
    [date]
)
VALUES
(
    'master_etl.dtsx',
    'etl_started',
    GETDATE()
);

-----------------------------------------------------------------------------------
-- This inserts records from the MASTER ETL that orchestrates the THREE SUB-MASTERS
-- It will insert records when the ELT COMPLETES
-----------------------------------------------------------------------------

INSERT INTO [etl_log_db].[dbo].[log_table]
(
    package_name,
    step,
    [date]
)
VALUES
(
    'master_etl.dtsx',
    'etl_completed',
    GETDATE()
);


 INSERT INTO [etl_log_db].[dbo].[event_handlers]
(
    package_name,
    event_type,
    date,
    error_code,
    error_description,
    source_name,
    execution_guid
)
VALUES
(
    ?,
    'ERROR',
    GETDATE(),
    ?,
    ?,
    ?,
    ?
);






SELECT *
  FROM [etl_log_db].[dbo].[config_ssis_package];

SELECT *
  FROM [etl_log_db].[dbo].[log_table];


SELECT [package_name] 
	FROM [etl_log_db].[dbo].[config_ssis_package]
	WHERE [active] = 1
	ORDER BY [order];

SELECT * FROM [etl_log_db].[dbo].[event_handlers];


--TRUNCATE TABLE [etl_log_db].[dbo].[log_table];
--DROP TABLE [etl_log_db].[dbo].[config_ssis_package];
