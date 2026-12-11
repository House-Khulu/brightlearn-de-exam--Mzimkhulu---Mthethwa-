--------------------------------------------------------
--Stored Procedure : Create usp_dwh_dim_store SAFE RERUN
--------------------------------------------------------
USE [dwh_brightlearn_sales];
GO

CREATE OR ALTER PROCEDURE [usp_create_dwh_dim_store]
AS
BEGIN
    SET NOCOUNT ON;

/* =========================================================================
   CREATE dwh_dim_store Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : dwh_brightlearn_sales
   Schema   : dbo
   ========================================================================= */

IF OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_store]','U') IS NULL
BEGIN

    CREATE TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_store] (

        [store_key] INT IDENTITY(1,1) NOT NULL,
        [store_name] VARCHAR(250) NOT NULL,
	    [store_city] VARCHAR(250) NOT NULL,
	    [store_province] VARCHAR(250) NOT NULL,
	    [store_region] VARCHAR(250) NOT NULL,
	    [store_manager] VARCHAR(250) NOT NULL,
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()

        CONSTRAINT [pk_store] 
            PRIMARY KEY (store_key),
        
    );
END;
END;