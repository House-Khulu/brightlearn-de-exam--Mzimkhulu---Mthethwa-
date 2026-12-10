-----------------------------------------------------------
--Stored Procedure : Create usp_stg_dim_product SAFE RERUN
-----------------------------------------------------------
USE [stg_brightlearn_sales]
GO

CREATE OR ALTER PROCEDURE [usp_create_stg_dim_product]
AS
BEGIN
    SET NOCOUNT ON;

/* =========================================================================
   CREATE stg_dim_product Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : stg_brightlearn_sales
   Schema   : dbo
   ========================================================================= */
IF OBJECT_ID('[stg_brightlearn_sales].[dbo].[stg_dim_product]', 'U') IS NULL
BEGIN

    CREATE TABLE [stg_brightlearn_sales].[dbo].[stg_dim_product] (

        [product_name] [nvarchar](50),
        [category] [nvarchar](50),
	    [sub_category] [nvarchar](50),
	    [sku] [nvarchar](50),
        [supplier] [nvarchar](50),
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()
    );

END;
END;    