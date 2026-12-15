/* =========================================================
   Stored Procedure : Add Special Date into the dwh_dim_date
   =========================================================*/
   USE [dwh_brightlearn_sales];
   GO

   CREATE OR ALTER PROCEDURE [usp_add_special_date]
   AS
   BEGIN
        SET NOCOUNT ON;
    
IF NOT EXISTS
(
    SELECT 1
    FROM [dbo].[dwh_dim_date]
    WHERE date_key = 99991231
)
BEGIN
    INSERT INTO [dbo].[dwh_dim_date]
    (
        date_key,
        full_date,
        [year],
        [quarter],
        [month],
        month_name,
        [day],
        day_name,
        day_of_week,
        is_weekend
    )
    VALUES
    (
        99991231,
        '9999-12-31',
        9999,
        4,
        12,
        'December',
        31,
        'Friday',
        5,
        0
    );
END;
END;