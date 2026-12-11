----------------------------------------------------------
--Stored Procedure : Create usp_dwh_dim_cashier SAFE RERUN
----------------------------------------------------------
USE [dwh_brightlearn_sales];
GO

CREATE OR ALTER PROCEDURE [usp_create_dwh_dim_cashier]
AS
BEGIN
    SET NOCOUNT ON;

/* =========================================================================
   CREATE dwh_dim_cashier Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : dwh_brightlearn_sales
   Schema   : dbo
   ========================================================================= */

IF OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_cashier ]','U') IS NULL
BEGIN

    CREATE TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_cashier] (

        [cashier_key] INT IDENTITY (1,1) NOT NULL,
        [cashier_name] VARCHAR(250) NOT NULL,
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()

        
        CONSTRAINT [pk_cashier] 
            PRIMARY KEY (cashier_key),
        
    );
END;
END;