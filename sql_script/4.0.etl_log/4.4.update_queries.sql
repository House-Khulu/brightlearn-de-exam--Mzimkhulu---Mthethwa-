/*============================================================
-- The following queries UPDATES the config_ssis_package TABLE
=============================================================*/
USE [etl_log_db];
GO

------------------------------------------------------------------------------------------
-- 1. This ADDS a column called "package_group" to accomodate the different layers of the ELT
------------------------------------------------------------------------------------------
IF COL_LENGTH('dbo.config_ssis_package', 'package_group') IS NULL
BEGIN
    ALTER TABLE dbo.config_ssis_package
    ADD package_group VARCHAR(50) NULL;
END;
GO


-------------------------------------------------------
-- 2. This adds package_group 'staging' between id 1 and 6
-------------------------------------------------------
UPDATE dbo.config_ssis_package
SET package_group = 'staging'
WHERE config_id BETWEEN 1 AND 6;
GO

-------------------------------------------------------
-- 3. This adds package_group 'clean' between id 7  and 11
-------------------------------------------------------
UPDATE dbo.config_ssis_package
SET package_group = 'clean'
WHERE config_id BETWEEN 7 AND 11;
GO

-------------------------------------------------------------------
-- 4. This adds package_group 'data_warehouse' between id 12 and 25
-------------------------------------------------------------------
UPDATE dbo.config_ssis_package
SET package_group = 'data_warehouse'
WHERE config_id BETWEEN 12 AND 25;



