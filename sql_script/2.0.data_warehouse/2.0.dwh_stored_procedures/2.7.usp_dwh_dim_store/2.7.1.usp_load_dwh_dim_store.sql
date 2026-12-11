/* ===================================================================================
   Stored Procedure : Load Data into the dwh_dim_store INSERT NEW DISTINCT RECORDS ONLY
   ==================================================================================== */
   USE [dwh_brightlearn_sales];
   GO

   CREATE OR ALTER PROCEDURE [usp_load_dwh_dim_store]
   AS
   BEGIN
        SET NOCOUNT ON;

/* ===================================================================
   INSERT INTO dwh_dim_store (SAFE RERUN)
   1.Used the SELECT DISTINCT Clause to return only unique values
   2.Then used the WHERE NOT EXISTS clause to avoid data duplication
   =================================================================== */

INSERT INTO [dwh_brightlearn_sales].[dbo].[dwh_dim_store]
(
           [store_name]
          ,[store_city]
          ,[store_province]
          ,[store_region]
          ,[store_manager]
)


SELECT DISTINCT
           c.[store_name],
           c.[store_city],
           c.[store_province],
           c.[store_region],
           c.[store_manager]

FROM [stg_brightlearn_sales].[dbo].[clean_dim_store] c
WHERE NOT EXISTS
(
    SELECT 1
    FROM [dwh_brightlearn_sales].[dbo].[dwh_dim_store] dwh
    WHERE dwh.[store_name] = c.[store_name]
      AND dwh.[store_city] = c.[store_city]
      AND dwh.[store_province] = c.[store_province]
      AND dwh.[store_region] = c.[store_region]
      AND dwh.[store_manager] = c.[store_manager]
      
);
END;
GO