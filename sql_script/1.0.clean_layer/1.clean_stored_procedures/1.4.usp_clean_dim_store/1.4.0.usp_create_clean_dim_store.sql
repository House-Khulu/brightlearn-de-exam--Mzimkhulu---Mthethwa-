--------------------------------------------------------
--Stored Procedure : Create usp_clean_dim_store SAFE RERUN
--------------------------------------------------------
USE [stg_brightlearn_sales]
GO

CREATE OR ALTER PROCEDURE [usp_create_clean_dim_store]
AS
BEGIN
    SET NOCOUNT ON;

/* =========================================================================
   CREATE clean_dim_store Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : stg_brightlearn_sales
   Schema   : dbo
   ========================================================================= */

IF OBJECT_ID('[stg_brightlearn_sales].[dbo].[clean_dim_store]', 'U') IS NULL
BEGIN
    CREATE TABLE [stg_brightlearn_sales].[dbo].[clean_dim_store] (

        [store_name] VARCHAR(250),
	    [store_city] VARCHAR(250),
	    [store_province] VARCHAR(250),
	    [store_region] VARCHAR(250),
	    [store_manager] VARCHAR(250),
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()
    );
END;
END;