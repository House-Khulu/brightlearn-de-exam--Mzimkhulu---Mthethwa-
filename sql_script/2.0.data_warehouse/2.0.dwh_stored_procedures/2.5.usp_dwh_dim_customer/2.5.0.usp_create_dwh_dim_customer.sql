-----------------------------------------------------------
--Stored Procedure : Create usp_dwh_dim_customer SAFE RERUN
-----------------------------------------------------------
USE [dwh_brightlearn_sales];
GO

CREATE OR ALTER PROCEDURE [usp_create_dwh_dim_customer]
AS
BEGIN
    SET NOCOUNT ON;

/* =========================================================================
   CREATE dwh_dim_customer Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : dwh_brightlearn_sales
   Schema   : dbo
   ========================================================================= */
IF OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_customer]','U') IS NULL
BEGIN

     CREATE TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_customer] (
      
        [customer_key] INT IDENTITY(1,1) NOT NULL,
        [city_key] INT,
	    [province_key] INT,
        [loyalty_tier_key] INT, 
        [email_key] INT,
        [customer_first_name] VARCHAR(250),
        [customer_last_name] VARCHAR(250),
        [customer_phone] VARCHAR(50),
        [customer_since_date_key] INT,
        [customer_since_status] VARCHAR (50),
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE(),

        CONSTRAINT [pk_dim_customer]
             PRIMARY KEY (customer_key),
        
        CONSTRAINT [uc_customer]
            UNIQUE (customer_phone)
    
)
END;
END