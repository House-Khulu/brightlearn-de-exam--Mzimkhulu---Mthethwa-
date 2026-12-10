-----------------------------------------------------------
--Stored Procedure : Create usp_clean_dim_product SAFE RERUN
-----------------------------------------------------------
USE [stg_brightlearn_sales]
GO

CREATE OR ALTER PROCEDURE [usp_create_clean_dim_product]
AS
BEGIN
    SET NOCOUNT ON;

/* =========================================================================
   CREATE clean_dim_product Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : stg_brightlearn_sales
   Schema   : dbo
   ========================================================================= */
IF OBJECT_ID('[stg_brightlearn_sales].[dbo].[clean_dim_product]', 'U') IS NULL
BEGIN

    CREATE TABLE [stg_brightlearn_sales].[dbo].[clean_dim_product] (

        [product_name] VARCHAR (250),
        [category] VARCHAR (250),
	    [sub_category] VARCHAR (250),
	    [sku] VARCHAR (250),
        [supplier] VARCHAR (250),
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()
    );
END;
END;    