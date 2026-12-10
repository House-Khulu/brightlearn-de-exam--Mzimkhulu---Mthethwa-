--------------------------------
--Checking for distinct customer
--------------------------------
SELECT DISTINCT
<<<<<<< HEAD
         [customer_first_name],
         [customer_last_name],
         [customer_email],
         [customer_phone],
         [customer_city],
         [customer_province],
         [customer_loyalty_tier],
         [customer_since]
=======
        [customer_first_name],
        [customer_last_name],
        [customer_email],
        [customer_phone],
        [customer_city],
        [customer_province],
        [customer_loyalty_tier],
        [customer_since]
>>>>>>> 6a40acf (1. I altered stg_dim_customer sql script and introduced FOUR CTEs to get rid of NULL values that were duplicating data and causing further duplication when loading the FACT table.)
  FROM [stg_brightlearn_sales].[dbo].[brightLearn_raw_data];
 

/* =========================================================================
   CREATE stg_dim_customer Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : stg_brightlearn_sales
   Schema   : dbo
   ========================================================================= */

IF OBJECT_ID('[stg_brightlearn_sales].[dbo].[stg_dim_customer]', 'U') IS NULL
BEGIN

    CREATE TABLE [stg_brightlearn_sales].[dbo].[stg_dim_customer] (

        [customer_first_name] [nvarchar](50) NULL,
        [customer_last_name] [nvarchar](50) NULL,
        [customer_email] [nvarchar](50) NULL,
        [customer_phone] INT NULL,
        [customer_city] [nvarchar](50) NULL,
	    [customer_province] [nvarchar](50) NULL,
        [customer_loyalty_tier] [nvarchar](50) NULL,
        [customer_since] [datetime2](7) NULL,
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()
    );

END;

/* ===================================================================
   INSERT INTO stg_dim_customer (SAFE RERUN)
   1.Used the SELECT DISTINCT Clause to return only unique values
   2.Then used the WHERE NOT EXISTS clause to avoid data duplication
   =================================================================== */
<<<<<<< HEAD
TRUNCATE TABLE [stg_brightlearn_sales].[dbo].[stg_dim_customer]
INSERT INTO [stg_brightlearn_sales].[dbo].[stg_dim_customer]
(
=======
------------------------------------------------------------------
-- CTE 1: Records WHERE customer_email IS NOT NULL
------------------------------------------------------------------

WITH cte_none_nulls AS (

    SELECT DISTINCT
>>>>>>> 6a40acf (1. I altered stg_dim_customer sql script and introduced FOUR CTEs to get rid of NULL values that were duplicating data and causing further duplication when loading the FACT table.)
        [customer_first_name],
        [customer_last_name],
        [customer_email],
        [customer_phone],
        [customer_city],
        [customer_province],
        [customer_loyalty_tier],
        [customer_since]
<<<<<<< HEAD
)

SELECT DISTINCT
        r.[customer_first_name],
        r.[customer_last_name],
        r.[customer_email], 
        r.[customer_phone],
        r.[customer_city],
        r.[customer_province],
        r.[customer_loyalty_tier],
        r.[customer_since]
FROM [stg_brightlearn_sales].[dbo].[brightlearn_raw_data] r
WHERE NOT EXISTS
(
    SELECT 1
    FROM [stg_brightlearn_sales].[dbo].[stg_dim_customer] c
    WHERE c.[customer_first_name] = r.[customer_first_name]
      AND c.[customer_last_name] = r.[customer_last_name]
      AND c.[customer_email] = r.[customer_email]
      AND c.[customer_phone] = r.[customer_phone]
      AND c.[customer_city] = r.[customer_city]
      AND c.[customer_province] = r.[customer_province]
      AND c.[customer_loyalty_tier] = r.[customer_loyalty_tier]
      AND c.[customer_since] = r.[customer_since]
=======

    FROM [stg_brightlearn_sales].[dbo].[brightlearn_raw_data]

    WHERE [customer_email] IS NOT NULL
      AND [customer_phone] = [customer_phone]
),

------------------------------------------------------------------
-- CTE 2: Records WHERE ALL CUSTOMER COLUMNS ARE NULL
------------------------------------------------------------------

cte_null AS (

    SELECT DISTINCT
        [customer_first_name],
        [customer_last_name],
        [customer_email],
        [customer_phone],
        [customer_city],
        [customer_province],
        [customer_loyalty_tier],
        [customer_since]

    FROM [stg_brightlearn_sales].[dbo].[brightlearn_raw_data]

    WHERE [customer_first_name] IS NULL
      AND [customer_last_name] IS NULL
      AND [customer_email] IS NULL
      AND [customer_phone] IS NULL
      AND [customer_city] IS NULL
      AND [customer_province] IS NULL
      AND [customer_loyalty_tier] IS NULL
      AND [customer_since] IS NULL
),

------------------------------------------------------------------
-- CTE 3: Records WHERE customer_email IS NULL
------------------------------------------------------------------

cte_nulls AS (

    SELECT DISTINCT
        [customer_first_name],
        [customer_last_name],
        [customer_email],
        [customer_phone],
        [customer_city],
        [customer_province],
        [customer_loyalty_tier],
        [customer_since]

    FROM [stg_brightlearn_sales].[dbo].[brightlearn_raw_data]

    WHERE [customer_first_name] IN
    (
        SELECT [customer_first_name]

        FROM [stg_brightlearn_sales].[dbo].[brightlearn_raw_data]

        GROUP BY [customer_first_name]

        HAVING COUNT([customer_email]) = 0
    )
),

-----------------------------------------------------------
-- CTE 4: COMBINE ALL THREE CTE RESULTS
-----------------------------------------------------------

cte_combined AS (

    SELECT * FROM cte_none_nulls

    UNION

    SELECT * FROM cte_null

    UNION

    SELECT * FROM cte_nulls
)

INSERT INTO [stg_brightlearn_sales].[dbo].[stg_dim_customer]
(
    [customer_first_name],
    [customer_last_name],
    [customer_email],
    [customer_phone],
    [customer_city],
    [customer_province],
    [customer_loyalty_tier],
    [customer_since]
)

SELECT
    src.[customer_first_name],
    src.[customer_last_name],
    src.[customer_email],
    src.[customer_phone],
    src.[customer_city],
    src.[customer_province],
    src.[customer_loyalty_tier],
    src.[customer_since]

FROM cte_combined AS src

WHERE NOT EXISTS
(
    SELECT 1

    FROM [stg_brightlearn_sales].[dbo].[stg_dim_customer] AS tgt

    WHERE
        (tgt.[customer_first_name] = src.[customer_first_name]
         OR (tgt.[customer_first_name] IS NULL AND src.[customer_first_name] IS NULL))

    AND (tgt.[customer_last_name] = src.[customer_last_name]
         OR (tgt.[customer_last_name] IS NULL AND src.[customer_last_name] IS NULL))

    AND (tgt.[customer_email] = src.[customer_email]
         OR (tgt.[customer_email] IS NULL AND src.[customer_email] IS NULL))

    AND (tgt.[customer_phone] = src.[customer_phone]
         OR (tgt.[customer_phone] IS NULL AND src.[customer_phone] IS NULL))

    AND (tgt.[customer_city] = src.[customer_city]
         OR (tgt.[customer_city] IS NULL AND src.[customer_city] IS NULL))

    AND (tgt.[customer_province] = src.[customer_province]
         OR (tgt.[customer_province] IS NULL AND src.[customer_province] IS NULL))

    AND (tgt.[customer_loyalty_tier] = src.[customer_loyalty_tier]
         OR (tgt.[customer_loyalty_tier] IS NULL AND src.[customer_loyalty_tier] IS NULL))

    AND (tgt.[customer_since] = src.[customer_since]
         OR (tgt.[customer_since] IS NULL AND src.[customer_since] IS NULL))
>>>>>>> 6a40acf (1. I altered stg_dim_customer sql script and introduced FOUR CTEs to get rid of NULL values that were duplicating data and causing further duplication when loading the FACT table.)
);

-----------------------
--View stg_dim_customer
-----------------------

SELECT * FROM [stg_brightlearn_sales].[dbo].[stg_dim_customer];






         