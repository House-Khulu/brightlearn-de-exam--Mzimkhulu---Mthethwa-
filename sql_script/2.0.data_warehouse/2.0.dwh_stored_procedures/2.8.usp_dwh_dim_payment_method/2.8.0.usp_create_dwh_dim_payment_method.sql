-------------------------------------------------------------------
--Stored Procedure : Create usp_dwh_dim_payment_method SAFE RERUN
-------------------------------------------------------------------
USE [dwh_brightlearn_sales];
GO

CREATE OR ALTER PROCEDURE [usp_create_dwh_dim_payment_method]
AS
BEGIN
    SET NOCOUNT ON;

/* =========================================================================
   CREATE dwh_dim_payment_method Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : dwh_brightlearn_sales
   Schema   : dbo
   ========================================================================= */
  
IF OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_payment_method]', 'U') IS NULL
BEGIN

    CREATE TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_payment_method] (
        
        [payment_method_key] INT IDENTITY(1,1) NOT NULL,
        [payment_method] VARCHAR(50) NOT NULL,
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()

        CONSTRAINT [pk_payment_method] 
            PRIMARY KEY (payment_method_key),
        
        CONSTRAINT [uc_payment_method]
            UNIQUE (payment_method)
    );
END;
END;