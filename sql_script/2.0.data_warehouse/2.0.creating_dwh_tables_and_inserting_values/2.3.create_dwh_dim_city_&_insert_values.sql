-----------------------------------------
--Checking for distinct customer_city
-----------------------------------------
SELECT DISTINCT
        [customer_city]
  FROM [stg_brightlearn_sales].[dbo].[clean_dim_customer];
 

/* =========================================================================
   CREATE dwh_dim_city Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : dwh_brightlearn_sales
   Schema   : dbo
   ========================================================================= */
IF OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_city]','U') IS NULL
BEGIN

     CREATE TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_city] (
        
        [city_key] INT IDENTITY(1,1) NOT NULL,
        [customer_city] VARCHAR (50) NOT NULL,
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()

        CONSTRAINT pk_dim_city
            PRIMARY KEY (city_key),

        CONSTRAINT uc_dim_city
            UNIQUE (city_key, customer_city)
)
END;

/* =====================================================
   INSERT INTO dwh_dim_city(SAFE RERUN)
   1.SELECT DISTINCT Clause to return only unique values
   2.WHERE NOT EXISTS clause to avoid data duplication
   =====================================================*/
INSERT INTO [dwh_brightlearn_sales].[dbo].[dwh_dim_city]
(
        [customer_city]
)

SELECT DISTINCT [customer_city]

        FROM [stg_brightlearn_sales].[dbo].[clean_dim_customer] c

      WHERE NOT EXISTS
(
      SELECT 1
      FROM [dwh_brightlearn_sales].[dbo].[dwh_dim_city] dwh

      WHERE c.[customer_city] = dwh.[customer_city]

);

-------------------
--View dwh_dim_city
-------------------

SELECT * FROM [dwh_brightlearn_sales].[dbo].[dwh_dim_city];
