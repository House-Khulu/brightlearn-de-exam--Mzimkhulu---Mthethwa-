----------------------------------------
--Checking for distinct stg_dim_customer
---------------------------------------
SELECT DISTINCT
      [customer_first_name],
      [customer_last_name],
      [customer_email],
      [customer_phone],
      [customer_city],
      [customer_province],
<<<<<<< HEAD
      [customer_loyalty_tier]
=======
      [customer_loyalty_tier],
>>>>>>> 6a40acf (1. I altered stg_dim_customer sql script and introduced FOUR CTEs to get rid of NULL values that were duplicating data and causing further duplication when loading the FACT table.)
      [customer_since]
  FROM [stg_brightlearn_sales].[dbo].[stg_dim_customer];

/* =========================================================================
   CREATE clean_dim_customer Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : stg_brightlearn_sales
   Schema   : dbo
   ========================================================================= */
IF OBJECT_ID('[stg_brightlearn_sales].[dbo].[clean_dim_customer]', 'U') IS NULL
BEGIN
     CREATE TABLE [stg_brightlearn_sales].[dbo].[clean_dim_customer] (
    
      [customer_first_name] VARCHAR (250),
      [customer_last_name] VARCHAR (250),
      [customer_email] VARCHAR (250),
<<<<<<< HEAD
      [customer_phone] [nvarchar](50),
=======
      [customer_phone] VARCHAR (50),
>>>>>>> 6a40acf (1. I altered stg_dim_customer sql script and introduced FOUR CTEs to get rid of NULL values that were duplicating data and causing further duplication when loading the FACT table.)
      [customer_city] VARCHAR (250),
	[customer_province] VARCHAR (250),
      [customer_loyalty_tier] VARCHAR (50),
      [customer_since] DATE,
      [customer_since_status] VARCHAR (50), 
      [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()

)
END;

/* ================================================================================================
   INSERT INTO clean_dim_customer (SAFE RERUN)
   1.SELECT DISTINCT Clause to return only unique values
   2.COALESCE function to replace the NULLs with the "UNKNOWN"
   3.TRIM fucntion to remove unwanted spaces
   4.UPPER fucntion to Capitalize all the characters
   5.CONVERT fucntion to accomodate the "UNKNOWN" value while using COALESCE from the customer_phone
   6.TRY_CONVERT function on date column
   6.WHERE NOT EXISTS clause to avoid data duplication
   =================================================================== */

WITH customer_cte AS (

SELECT DISTINCT

      COALESCE(TRIM(UPPER(customer_first_name)),'UNKNOWN') AS customer_first_name,

      COALESCE(TRIM(UPPER(customer_last_name)),'UNKNOWN') AS customer_last_name,

      COALESCE(TRIM(LOWER(customer_email)),'unknown') AS customer_email,

      COALESCE(CONVERT(nvarchar(50), customer_phone),'UNKNOWN') AS customer_phone, 

      COALESCE(TRIM(UPPER(customer_city)),'UNKNOWN') AS customer_city,                                       
    
      COALESCE(TRIM(UPPER(customer_province)),'UNKNOWN') AS customer_province, 
    
      COALESCE(TRIM(UPPER(customer_loyalty_tier)),'UNKNOWN') AS customer_loyalty_tier,
      
      COALESCE(
<<<<<<< HEAD
        TRY_CONVERT(DATE, customer_since, 103),
        TRY_CONVERT(DATE, customer_since, 106),
        TRY_CONVERT(DATE, customer_since, 23),
=======
        TRY_CONVERT(DATE, customer_since),
>>>>>>> 6a40acf (1. I altered stg_dim_customer sql script and introduced FOUR CTEs to get rid of NULL values that were duplicating data and causing further duplication when loading the FACT table.)
        TRY_CONVERT(DATE, '9999-12-31')
        ) AS customer_since,

     CASE
        WHEN customer_since IS NULL THEN 'MISSING'
        ELSE 'VALID'
    END AS customer_since_status

FROM [stg_brightlearn_sales].[dbo].[stg_dim_customer] 
                
)


INSERT INTO [stg_brightlearn_sales].[dbo].[clean_dim_customer]
(
      [customer_first_name],
      [customer_last_name],
      [customer_email],
      [customer_phone],
      [customer_city],
      [customer_province],
      [customer_loyalty_tier],
      [customer_since],
      [customer_since_status]
<<<<<<< HEAD
      
) 
=======
     
)
>>>>>>> 6a40acf (1. I altered stg_dim_customer sql script and introduced FOUR CTEs to get rid of NULL values that were duplicating data and causing further duplication when loading the FACT table.)

-- From the CTE query
SELECT * FROM customer_cte cc

      WHERE NOT EXISTS
(
      SELECT 1
      FROM [stg_brightlearn_sales].[dbo].[clean_dim_customer] c

      WHERE c.[customer_first_name] = cc.[customer_first_name]
      AND c.[customer_last_name] = cc.[customer_last_name]
      AND c.[customer_email] = cc.[customer_email]
      AND c.[customer_phone] = cc.[customer_phone]
      AND c.[customer_city] = cc.[customer_city]
      AND c.[customer_province] = cc.[customer_province]
      AND c.[customer_loyalty_tier] = cc.[customer_loyalty_tier]
      AND c.[customer_since] = cc.[customer_since]
      AND c.[customer_since_status] = cc.[customer_since_status]
);

--------------------------
--View clean_dim_customer
--------------------------

SELECT * FROM [stg_brightlearn_sales].[dbo].[clean_dim_customer];

