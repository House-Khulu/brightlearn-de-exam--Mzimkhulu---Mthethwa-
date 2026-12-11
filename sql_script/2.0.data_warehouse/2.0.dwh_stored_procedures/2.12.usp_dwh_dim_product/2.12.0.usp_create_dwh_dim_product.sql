-----------------------------------------------------------
--Stored Procedure : Create usp_dwh_dim_product SAFE RERUN
-----------------------------------------------------------
USE [dwh_brightlearn_sales];
GO

CREATE OR ALTER PROCEDURE [usp_create_dwh_dim_product]
AS
BEGIN
    SET NOCOUNT ON;

/* =========================================================================
   CREATE dwh_dim_product Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : dwh_brightlearn_sales
   Schema   : dbo
   ========================================================================= */

IF OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_product]', 'U') IS NULL
BEGIN

    CREATE TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_product] (

        [product_key] INT IDENTITY(1,1) NOT NULL,
        [category_key] INT,
	    [sub_category_key] INT,
        [supplier_key] INT,
        [product_name] VARCHAR(250) NOT NULL,
	    [sku] VARCHAR(250) NOT NULL,
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()

        CONSTRAINT [pk_product] 
            PRIMARY KEY (product_key),
        
        CONSTRAINT [uc_product]
            UNIQUE (product_name, sku)
    );
END;
END;    