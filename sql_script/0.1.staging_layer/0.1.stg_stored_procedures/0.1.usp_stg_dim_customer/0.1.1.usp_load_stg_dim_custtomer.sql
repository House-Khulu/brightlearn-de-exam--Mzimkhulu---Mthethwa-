/* =======================================================================================
   Stored Procedure : Load Data into the stg_dim_customer INSERT NEW DISTINCT RECORDS ONLY
   ======================================================================================= */
   USE[stg_brightlearn_sales];
   GO

   CREATE OR ALTER PROCEDURE [usp_load_stg_dim_customer]
   AS
   BEGIN
        SET NOCOUNT ON;

/* ===================================================================
   INSERT INTO stg_dim_customer (SAFE RERUN)
   1.Used the SELECT DISTINCT Clause to return only unique values
   2.Then used the WHERE NOT EXISTS clause to avoid data duplication
   =================================================================== */
------------------------------------------------------------------
-- CTE 1: Records WHERE customer_email IS NOT NULL
------------------------------------------------------------------

WITH cte_none_nulls AS (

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
);
END;

