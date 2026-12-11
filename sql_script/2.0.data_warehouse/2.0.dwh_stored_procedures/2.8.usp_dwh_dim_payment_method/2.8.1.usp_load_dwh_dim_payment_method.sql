/* ==============================================================================================
   Stored Procedure : Load Data into the dwh_dim_payment_method INSERT NEW DISTINCT RECORDS ONLY
   ============================================================================================== */
   USE [dwh_brightlearn_sales];
   GO

   CREATE OR ALTER PROCEDURE [usp_load_dwh_dim_payment_method]
   AS
   BEGIN
        SET NOCOUNT ON;

/* ===================================================================
   INSERT INTO clean_dim_payment_method (SAFE RERUN)
   1.Used the SELECT DISTINCT Clause to return only unique values
   2.Then used the WHERE NOT EXISTS clause to avoid data duplication
   =================================================================== */

INSERT INTO [dwh_brightlearn_sales].[dbo].[dwh_dim_payment_method]
(
        [payment_method]
)


SELECT DISTINCT c.[payment_method]

FROM [stg_brightlearn_sales].[dbo].[clean_dim_payment_method] c
WHERE NOT EXISTS
(
    SELECT 1
    FROM [dwh_brightlearn_sales].[dbo].[dwh_dim_payment_method] dwh
    WHERE c.[payment_method] = dwh.[payment_method]
   
);
END;
GO

