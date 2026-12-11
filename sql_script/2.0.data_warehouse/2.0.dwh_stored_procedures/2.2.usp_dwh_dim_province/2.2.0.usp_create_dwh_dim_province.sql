-----------------------------------------------------------
--Stored Procedure : Create usp_dwh_dim_province SAFE RERUN
-----------------------------------------------------------
USE [dwh_brightlearn_sales];
GO


CREATE OR ALTER PROCEDURE [usp_create_dwh_dim_province]
AS
BEGIN
    SET NOCOUNT ON;

/* =========================================================================
   CREATE dwh_dim_province Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : dwh_brightlearn_sales
   Schema   : dbo
   ========================================================================= */
IF OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_province]','U') IS NULL
BEGIN

     CREATE TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_province] (
       
        [province_key] INT IDENTITY(1,1) NOT NULL,
        [customer_province] VARCHAR (50) NOT NULL,
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()

        CONSTRAINT pk_dim_province
            PRIMARY KEY (province_key),

        CONSTRAINT uc_dim_province
            UNIQUE (customer_province)
)
END;
END