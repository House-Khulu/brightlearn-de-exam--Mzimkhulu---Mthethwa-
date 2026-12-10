-----------------------------------------------------------
--Stored Procedure : Create usp_clean_dim_customer SAFE RERUN
-----------------------------------------------------------
USE [stg_brightlearn_sales]
GO

CREATE OR ALTER PROCEDURE [usp_create_clean_dim_customer]
AS
BEGIN
    SET NOCOUNT ON;

/* =========================================================================
   CREATE clean_dim_customer Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : stg_brightlearn_sales
   Schema   : dbo
   ========================================================================= */
IF OBJECT_ID('[stg_brightlearn_sales].[dbo].[clean_dim_customer]', 'U') IS NULL
BEGIN
     CREATE TABLE [stg_brightlearn_sales].[dbo].[clean_dim_customer] (
    
      [customer_first_name] VARCHAR (250),
      [customer_last_name] VARCHAR (250),
      [customer_email] VARCHAR (250),
      [customer_phone] VARCHAR (50),
      [customer_city] VARCHAR (250),
      [customer_province] VARCHAR (50),
      [customer_loyalty_tier] VARCHAR (50),
      [customer_since] DATE,
      [customer_since_status] VARCHAR (50), 
      [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()

)
END;
END