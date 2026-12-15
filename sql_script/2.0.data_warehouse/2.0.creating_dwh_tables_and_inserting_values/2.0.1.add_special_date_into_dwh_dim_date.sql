
/*----------------------------------------------------------------
  INSERT SPECIAL DATE INTO DWH_DIM_DATE
  Special Date: 9999-12-31
  Date Key: 99991231
  Idempotent INSERT
----------------------------------------------------------------*/

USE [dwh_brightlearn_sales];
GO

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
GO

