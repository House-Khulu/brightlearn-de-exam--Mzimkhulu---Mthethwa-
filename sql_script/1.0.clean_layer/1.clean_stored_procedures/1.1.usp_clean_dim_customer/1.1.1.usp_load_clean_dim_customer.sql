/* =======================================================================================
   Stored Procedure : Load Data into the clean_dim_customer INSERT NEW DISTINCT RECORDS ONLY
   ======================================================================================= */
   use [stg_brightlearn_sales]
   go

   CREATE OR ALTER PROCEDURE [usp_load_clean_dim_customer]
   AS
   BEGIN
        SET NOCOUNT ON;

/* ================================================================================================
   INSERT INTO clean_dim_customer (SAFE RERUN)
   1.SELECT DISTINCT Clause to return only unique values
   2.COALESCE function to replace the NULLs with the "UNKNOWN"
   3.TRIM fucntion to remove unwanted spaces
   4.UPPER fucntion to Capitalize all the characters
   5.CONVERT fucntion to accomodate the "UNKNOWN" value while using COALESCE from the customer_phone
   6.WHERE NOT EXISTS clause to avoid data duplication
   =================================================================== */
WITH customer_cte AS (

SELECT DISTINCT

      COALESCE(TRIM(UPPER(customer_first_name)),'UNKNOWN') AS customer_first_name,

      COALESCE(TRIM(UPPER(customer_last_name)),'UNKNOWN') AS customer_last_name,

      COALESCE(TRIM(LOWER(customer_email)),'unknown') AS customer_email,

      COALESCE(CONVERT(VARCHAR(50), customer_phone),'UNKNOWN') AS customer_phone, 

      COALESCE(TRIM(UPPER(customer_city)),'UNKNOWN') AS customer_city,                                       
    
      COALESCE(TRIM(UPPER(customer_province)),'UNKNOWN') AS customer_province, 
    
      COALESCE(TRIM(UPPER(customer_loyalty_tier)),'UNKNOWN') AS customer_loyalty_tier,
      
      COALESCE(
        TRY_CONVERT(DATE, customer_since, 103),
        TRY_CONVERT(DATE, customer_since, 106),
        TRY_CONVERT(DATE, customer_since, 23),
        TRY_CONVERT(DATE, customer_since),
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
     
) 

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
END;