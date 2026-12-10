-------------------------------------------------------------------
--Stored Procedure : Create usp_clean_dim_payment_method SAFE RERUN
-------------------------------------------------------------------
USE [stg_brightlearn_sales]
GO

CREATE OR ALTER PROCEDURE [usp_create_clean_dim_payment_method]
AS
BEGIN
    SET NOCOUNT ON;

/* ================================================================================
   CREATE clean_dim_payment_method Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : stg_brightlearn_sales
   Schema   : dbo
   ================================================================================*/
IF OBJECT_ID('[stg_brightlearn_sales].[dbo].[clean_dim_payment_method]', 'U') IS NULL
BEGIN

    CREATE TABLE [stg_brightlearn_sales].[dbo].[clean_dim_payment_method] (
        
        [payment_method] [nvarchar](50) NOT NULL,
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()
    );
END;
END;