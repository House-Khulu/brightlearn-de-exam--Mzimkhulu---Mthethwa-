-----------------------------------------------------
--Stored Procedure : Create usp_fact-sales SAFE RERUN
-----------------------------------------------------
USE [dwh_brightlearn_sales];
GO

CREATE OR ALTER PROCEDURE [usp_create_fact_sales]
AS
BEGIN
    SET NOCOUNT ON;

/* =========================================================================
   CREATE Fact Sales Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : dwh_brightlearn_sales
   Schema   : dbo
   ========================================================================= */

IF OBJECT_ID('[dwh_brightlearn_sales].[dbo].[fact_sales]','U') IS NULL
BEGIN

    CREATE TABLE [dwh_brightlearn_sales].[dbo].[fact_sales] (

        [sales_key] INT IDENTITY(1,1) NOT NULL,

        ---------------------
        -- Date Foreign Key
        ---------------------

        [transaction_date_key] INT NULL,
        
        -------------------------
        -- Dimension Foreign Keys
        -------------------------

        [customer_key] INT NULL,
        [store_key] INT NULL,
        [cashier_key] INT NULL,
        [product_key] INT NULL,
        [payment_method_key] INT NULL,

        ------------
        -- Measures
        ------------
        [transaction_amount] DECIMAL (10,2),
        [transaction_amount_status] VARCHAR (50),
        [transaction_discount] DECIMAL (10,2),
        [unit_price] DECIMAL (10,2),
        [cost_price] DECIMAL (10,2),
        [qty] INT,
        [line_amount] DECIMAL (10,2),
        [stock_on_hand] INT,
        [reorder_threshold] INT,
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()

         CONSTRAINT [pk_sales] 
            PRIMARY KEY (sales_key),
        

    );
    END;
END