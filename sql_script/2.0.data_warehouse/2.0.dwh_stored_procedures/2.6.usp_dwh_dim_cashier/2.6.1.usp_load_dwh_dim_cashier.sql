/* ========================================================================================
   Stored Procedure : Load Data into the dwh_dim_cashier INSERT NEW DISTINCT RECORDS ONLY
   ======================================================================================== */
   USE [dwh_brightlearn_sales];
   GO

   CREATE OR ALTER PROCEDURE [usp_load_dwh_dim_cashier]
   AS
   BEGIN
        SET NOCOUNT ON;
/* ===================================================================
   INSERT INTO clean_dim_cashier (SAFE RERUN)
   1.Used the SELECT DISTINCT Clause to return only unique values
   2.Then used the WHERE NOT EXISTS clause to avoid data duplication
   =================================================================== */

INSERT INTO [dwh_brightlearn_sales].[dbo].[dwh_dim_cashier]
(
        [cashier_name]
)


SELECT DISTINCT 
        c.[cashier_name]

FROM [stg_brightlearn_sales].[dbo].[clean_dim_cashier] c
WHERE NOT EXISTS
(
    SELECT 1
    FROM [dwh_brightlearn_sales].[dbo].[dwh_dim_cashier] dwh
    WHERE c.[cashier_name] = dwh.[cashier_name]
   
);
END;
GO
