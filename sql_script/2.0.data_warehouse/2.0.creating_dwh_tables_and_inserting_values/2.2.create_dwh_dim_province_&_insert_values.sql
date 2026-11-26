-----------------------------------------
--Checking for distinct customer_province
-----------------------------------------
SELECT DISTINCT
        [customer_province]
  FROM [stg_brightlearn_sales].[dbo].[clean_dim_customer];
 

/* =========================================================================
   CREATE dwh_dim_province Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : dwh_brightlearn_sales
   Schema   : dbo
   ========================================================================= */
IF OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_province]','U') IS NULL
BEGIN

     CREATE TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_province] (
        
        [province_key] INT IDENTITY(1,1) NOT NULL,
        [customer_province] VARCHAR (50) NOT NULL,
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()

        CONSTRAINT pk_dim_province
            PRIMARY KEY (province_key),

        CONSTRAINT uc_dim_province
            UNIQUE (province_key, customer_province)
)
END;

/* ================================================================================================
   INSERT INTO dwh_dim_province(SAFE RERUN)
   1.SELECT DISTINCT Clause to return only unique values
   2.WHERE NOT EXISTS clause to avoid data duplication
   =================================================================== */
INSERT INTO [dwh_brightlearn_sales].[dbo].[dwh_dim_province]
(
        [customer_province]
)

SELECT DISTINCT [customer_province]

        FROM [stg_brightlearn_sales].[dbo].[clean_dim_customer] c

      WHERE NOT EXISTS
(
      SELECT 1
      FROM [dwh_brightlearn_sales].[dbo].[dwh_dim_province] dwh

      WHERE c.[customer_province] = dwh.[customer_province]

);

------------------------
--View dwh_dim_province
------------------------

SELECT * FROM [dwh_brightlearn_sales].[dbo].[dwh_dim_province];
