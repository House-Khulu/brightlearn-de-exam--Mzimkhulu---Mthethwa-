/* =======================================================================================
   Stored Procedure : Load Data into the clean_dim_product INSERT NEW DISTINCT RECORDS ONLY
   ======================================================================================= */
   USE [stg_brightlearn_sales]
   GO

   CREATE OR ALTER PROCEDURE [usp_load_clean_dim_product]
   AS
   BEGIN
        SET NOCOUNT ON;

/* ===================================================================
   INSERT INTO clean_dim_product (SAFE RERUN)
   1.SELECT DISTINCT Clause to return only unique values
   2.TRIM fucntion to remove unwanted spaces
   3.WHERE NOT EXISTS clause to avoid data duplication
   =================================================================== */

WITH product_cte AS (

        SELECT DISTINCT

        TRIM(UPPER(product_name)) AS product_name,

        COALESCE(TRIM(UPPER(category)), 'UNKNOWN') AS category,

        TRIM(UPPER(sub_category)) AS sub_category,

        TRIM(UPPER(sku)) AS sku, 

        TRIM(UPPER(supplier)) AS supplier

        FROM [stg_brightlearn_sales].[dbo].[stg_dim_product] 
)   

INSERT INTO [stg_brightlearn_sales].[dbo].[clean_dim_product]
(
        [product_name],
        [category],
        [sub_category],
        [sku],
        [supplier]
)

-- From the CTE query
SELECT * FROM product_cte pc


WHERE NOT EXISTS
(
    SELECT 1
    FROM [stg_brightlearn_sales].[dbo].[clean_dim_product] p
    WHERE p.[product_name] = pc.[product_name]
      AND p.[category] = pc.[category]
      AND p.[sub_category] = pc.[sub_category]
      AND p.[sku] = pc.[sku]
      AND p.[supplier] = pc.[supplier]
      
);
END;
GO