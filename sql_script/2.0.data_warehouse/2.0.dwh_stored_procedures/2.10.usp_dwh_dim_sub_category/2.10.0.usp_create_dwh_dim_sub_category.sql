-----------------------------------------------------------
--Stored Procedure : Create usp_dwh_dim_sub_category SAFE RERUN
-----------------------------------------------------------
USE [dwh_brightlearn_sales];
GO

CREATE OR ALTER PROCEDURE [usp_create_dwh_dim_sub_category]
AS
BEGIN
    SET NOCOUNT ON;

/* =========================================================================
   CREATE dwh_dim_sub_category Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : dwh_brightlearn_sales
   Schema   : dbo
   ========================================================================= */

IF OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_sub_category]','U') IS NULL
BEGIN

    CREATE TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_sub_category] (

        [sub_category_key] INT IDENTITY(1,1) NOT NULL,
        [sub_category] VARCHAR(250) NOT NULL,
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()

        CONSTRAINT [pk_sub_category] 
            PRIMARY KEY (sub_category_key),
        
        CONSTRAINT [uc_sub_category]
            UNIQUE (sub_category)
    );
END;
END