-----------------------------------------------------------
--Stored Procedure : Create usp_dwh_dim_supplier SAFE RERUN
-----------------------------------------------------------
USE [dwh_brightlearn_sales];
GO

CREATE OR ALTER PROCEDURE [usp_create_dwh_dim_supplier]
AS
BEGIN
    SET NOCOUNT ON;

/* =========================================================================
   CREATE dwh_dim_supplier Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : dwh_brightlearn_sales
   Schema   : dbo
   ========================================================================= */

IF OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_supplier]','U') IS NULL
BEGIN

    CREATE TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_supplier] (

        [supplier_key] INT IDENTITY(1,1) NOT NULL,
        [supplier] VARCHAR(250) NOT NULL,
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()

        CONSTRAINT [pk_supplier] 
            PRIMARY KEY (supplier_key),
        
        CONSTRAINT [uc_supplier]
            UNIQUE (supplier)
    );
END;
END