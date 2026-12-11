-----------------------------------------------------------
--Stored Procedure : Create usp_dwh_dim_email SAFE RERUN
-----------------------------------------------------------
USE [dwh_brightlearn_sales];
GO


CREATE OR ALTER PROCEDURE [usp_create_dwh_dim_email]
AS
BEGIN
    SET NOCOUNT ON;

/* ===============================================================================
   CREATE dwh_dim_email Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : dwh_brightlearn_sales
   Schema   : dbo
   =============================================================================== */

IF OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_email]','U') IS NULL
BEGIN

    CREATE TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_email] (

        [email_key] INT IDENTITY(1,1) NOT NULL,
        [customer_email] VARCHAR (250) NOT NULL,
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE(),

        CONSTRAINT [pk_email] 
            PRIMARY KEY (email_key),
        
        CONSTRAINT [uc_email]
           UNIQUE (customer_email)

    )
END;
END