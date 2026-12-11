---------------------------------------------------------------
--Stored Procedure : Create usp_dwh_dim_loyalty_tier SAFE RERUN
---------------------------------------------------------------
USE [dwh_brightlearn_sales]
GO

CREATE OR ALTER PROCEDURE [usp_create_dwh_dim_loyalty_tier]
AS
BEGIN
    SET NOCOUNT ON;

/* =============================================================================
   CREATE dwh_dim_loyalty_tier Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : dwh_brightlearn_sales
   Schema   : dbo
   ========================================================================== */
IF OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_loyalty_tier]','U') IS NULL
BEGIN

     CREATE TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_loyalty_tier] (
        
        [loyalty_tier_key] INT IDENTITY(1,1) NOT NULL,
        [customer_loyalty_tier] VARCHAR (50) NOT NULL,
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()

        CONSTRAINT pk_dim_loyalty_tier
            PRIMARY KEY (loyalty_tier_key),

        CONSTRAINT uc_dim_loyalty_tier
            UNIQUE (customer_loyalty_tier)
)
END;
END