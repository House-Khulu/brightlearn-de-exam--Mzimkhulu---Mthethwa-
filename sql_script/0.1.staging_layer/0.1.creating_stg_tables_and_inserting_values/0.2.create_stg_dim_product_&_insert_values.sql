--------------------------------
--Checking for distinct product
--------------------------------
 SELECT DISTINCT 
       [product_name]
      ,[category]
      ,[sub_category]
      ,[sku]
      ,[supplier]
  FROM [stg_brightlearn_sales].[dbo].[brightLearn_raw_data];

/* =========================================================================
   CREATE stg_dim_product Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : stg_brightlearn_sales
   Schema   : dbo
   ========================================================================= */

IF OBJECT_ID('[stg_brightlearn_sales].[dbo].[stg_dim_product]', 'U') IS NULL
BEGIN

    CREATE TABLE [stg_brightlearn_sales].[dbo].[stg_dim_product] (

        [product_name] [nvarchar](50),
        [category] [nvarchar](50),
	    [sub_category] [nvarchar](50),
	    [sku] [nvarchar](50),
        [supplier] [nvarchar](50),
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()
    );

END;

/* ===================================================================
   INSERT INTO stg_dim_product (SAFE RERUN)
   1.Used the SELECT DISTINCT Clause to return only unique values
   2.Then used the WHERE NOT EXISTS clause to avoid data duplication
   =================================================================== */

-------------------------------------------
-- CTE 1: Records WHERE category IS NOT NULL
-------------------------------------------
WITH cte_not_null AS (

    SELECT DISTINCT
        [product_name],
        [category],
        [sub_category],
        [sku],
        [supplier]

    FROM [stg_brightlearn_sales].[dbo].[brightlearn_raw_data]

    WHERE [category] IS NOT NULL
),

---------------------------------------
-- CTE 2: Records WHERE category IS NULL
---------------------------------------
cte_null AS (

    SELECT DISTINCT
        [product_name],
        [category],
        [sub_category],
        [sku],
        [supplier]

    FROM [stg_brightlearn_sales].[dbo].[brightlearn_raw_data]

    WHERE [product_name] IN
    (

        SELECT [product_name]
        FROM [stg_brightlearn_sales].[dbo].[brightlearn_raw_data]
        GROUP BY [product_name]
        HAVING COUNT(category) = 0
    )
),


-------------------------------------
-- CTE 3: COMBINE BOTH CTE RESULTS
-------------------------------------
cte_combined AS (

    SELECT * FROM cte_not_null

    UNION

    SELECT * FROM cte_null

)

INSERT INTO [stg_brightlearn_sales].[dbo].[stg_dim_product]
(
    [product_name],
    [category],
    [sub_category],
    [sku],
    [supplier]
)

SELECT
    cc.[product_name],
    cc.[category],
    cc.[sub_category],
    cc.[sku],
    cc.[supplier]

FROM cte_combined AS cc

WHERE NOT EXISTS (

    SELECT 1

    FROM [stg_brightlearn_sales].[dbo].[stg_dim_product] AS tgt

    WHERE  (tgt.[product_name] = cc.[product_name]
         OR (tgt.[product_name] IS NULL AND cc.[product_name] IS NULL))

    AND (tgt.[category] = cc.[category]
         OR (tgt.[category] IS NULL AND cc.[category] IS NULL))

    AND (tgt.[sub_category] = cc.[sub_category]
         OR (tgt.[sub_category] IS NULL AND cc.[sub_category] IS NULL))

    AND (tgt.[sku] = cc.[sku]
         OR (tgt.[sku] IS NULL AND cc.[sku] IS NULL))

    AND (tgt.[supplier] = cc.[supplier]
         OR (tgt.[supplier] IS NULL AND cc.[supplier] IS NULL))


)

Order by [product_name];

-----------------------
--View stg_dim_product
-----------------------

SELECT * FROM [stg_brightlearn_sales].[dbo].[stg_dim_product];



