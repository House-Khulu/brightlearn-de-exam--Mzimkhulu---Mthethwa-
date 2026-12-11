/* =======================================================================================
   Stored Procedure : Load Data into the dwh_dim_sub_category INSERT NEW DISTINCT RECORDS ONLY
   ======================================================================================= */
   USE [dwh_brightlearn_sales];
   GO

   CREATE OR ALTER PROCEDURE [usp_load_dwh_dim_sub_category]
   AS
   BEGIN
        SET NOCOUNT ON;

/* ===================================================================
   INSERT INTO dwh_dim_sub_category (SAFE RERUN)
   1.Used the SELECT DISTINCT Clause to return only unique values
   2.Then used the WHERE NOT EXISTS clause to avoid data duplication
   =================================================================== */

INSERT INTO [dwh_brightlearn_sales].[dbo].[dwh_dim_sub_category]
(
        [sub_category]
)


SELECT DISTINCT [sub_category]  

FROM [stg_brightlearn_sales].[dbo].[clean_dim_product] c
WHERE NOT EXISTS
(
    SELECT 1
    FROM [dwh_brightlearn_sales].[dbo].[dwh_dim_sub_category] dwh
    WHERE c.[sub_category] = dwh.[sub_category]
   
);
END;
GO