---------------------------------------------
--Checking for distinct customer_loyalty_tier
---------------------------------------------
SELECT DISTINCT
        [customer_loyalty_tier]
  FROM [stg_brightlearn_sales].[dbo].[clean_dim_customer];
 

/* =========================================================================
   CREATE dwh_dim_loyalty_tier Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : dwh_brightlearn_sales
   Schema   : dbo
   ========================================================================= */
IF OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_loyalty_tier]','U') IS NULL
BEGIN

     CREATE TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_loyalty_tier] (
        
        [loyalty_tier_key] INT IDENTITY(1,1) NOT NULL,
        [customer_loyalty_tier] VARCHAR (50) NOT NULL,
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()

        CONSTRAINT pk_dim_loyalty_tier
            PRIMARY KEY (loyalty_tier_key),

        CONSTRAINT uc_dim_loyalty_tier
            UNIQUE (loyalty_tier_key, customer_loyalty_tier)
)
END;

/* ================================================================================================
   INSERT INTO dwh_dim_loyalty_tier (SAFE RERUN)
   1.SELECT DISTINCT Clause to return only unique values
   2.WHERE NOT EXISTS clause to avoid data duplication
   =================================================================== */
INSERT INTO [dwh_brightlearn_sales].[dbo].[dwh_dim_loyalty_tier]
(
        [customer_loyalty_tier]
)

SELECT DISTINCT [customer_loyalty_tier]

        FROM [stg_brightlearn_sales].[dbo].[clean_dim_customer] c

      WHERE NOT EXISTS
(
      SELECT 1
      FROM [dwh_brightlearn_sales].[dbo].[dwh_dim_loyalty_tier] dwh

      WHERE c.[customer_loyalty_tier] = dwh.[customer_loyalty_tier]

);

--------------------------
--View dwh_dim_loyalty_tier
--------------------------

SELECT * FROM [dwh_brightlearn_sales].[dbo].[dwh_dim_loyalty_tier];
