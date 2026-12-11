-----------------------------------------------------------
--Stored Procedure : Create usp_dwh_dim_date SAFE RERUN
-----------------------------------------------------------
USE [dwh_brightlearn_sales];
GO

CREATE OR ALTER PROCEDURE [usp_create_dwh_dim_date]
AS
BEGIN
    SET NOCOUNT ON;

/* ==========================================
   CREATE DIM_DATE
   ========================================== */

IF OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_date]', 'U') IS NULL
BEGIN

    CREATE TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_date]
    (
        date_key        INT PRIMARY KEY,     -- YYYYMMDD
        full_date       DATE,
        year            INT,
        quarter         INT,
        month           INT,
        month_name      VARCHAR(20),
        day             INT,
        day_name        VARCHAR(20),
        day_of_week     INT,
        is_weekend      BIT
    );

END;
END