--------------------------
-- Create ETL LOG database
--------------------------

IF DB_ID ('etl_log_db') IS NULL
CREATE DATABASE [etl_log_db];
GO
