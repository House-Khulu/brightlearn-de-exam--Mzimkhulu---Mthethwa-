/* ==========================================================================================
   Stored Procedure : Load Data into the dwh_dim_loyalty_tier INSERT NEW DISTINCT RECORDS ONLY
   ======================================================================================== */
   USE [dwh_brightlearn_sales]
   GO

   CREATE OR ALTER PROCEDURE [usp_load_dwh_dim_loyalty_tier]
   AS
   BEGIN
        SET NOCOUNT ON;

/* ===================================================================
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

END;
GO