/* ====================================================================================
   Stored Procedure : Load Data into the dwh_dim_email INSERT NEW DISTINCT RECORDS ONLY
   ==================================================================================== */
USE [dwh_brightlearn_sales];
GO


CREATE OR ALTER PROCEDURE [usp_load_dwh_dim_email]
AS
BEGIN
    SET NOCOUNT ON;

/* ===================================================================
   INSERT INTO dwh_dim_email (SAFE RERUN)
   1.Used the SELECT DISTINCT Clause to return only unique values
   2.Then used the WHERE NOT EXISTS clause to avoid data duplication
   =================================================================== */
INSERT INTO [dwh_brightlearn_sales].[dbo].[dwh_dim_email]
(
   
    [customer_email]
)

SELECT DISTINCT
    [customer_email]

FROM [stg_brightlearn_sales].[dbo].[clean_dim_customer] AS c


WHERE NOT EXISTS
(
    SELECT 1
    FROM [dwh_brightlearn_sales].[dbo].[dwh_dim_email] AS dwh
    WHERE dwh.customer_email = c.customer_email
);
END;
