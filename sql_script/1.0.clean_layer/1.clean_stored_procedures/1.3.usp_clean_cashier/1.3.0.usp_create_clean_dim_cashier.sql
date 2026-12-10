----------------------------------------------------------
--Stored Procedure : Create usp_clean_dim_cashier SAFE RERUN
----------------------------------------------------------
USE [stg_brightlearn_sales]
GO

CREATE OR ALTER PROCEDURE [usp_create_clean_dim_cashier]
AS
BEGIN
    SET NOCOUNT ON;

/* =========================================================================
   CREATE clean_dim_cashierTable using the IF NOT EXISTS clause (SAFE RERUN)
   Database : stg_brightlearn_sales
   Schema   : dbo
   ========================================================================= */


IF OBJECT_ID('[stg_brightlearn_sales].[dbo].[clean_dim_cashier ]','U') IS NULL
BEGIN
    CREATE TABLE [stg_brightlearn_sales].[dbo].[clean_dim_cashier] (
   
        [cashier_name] VARCHAR (250),
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()
    );

END;
END;