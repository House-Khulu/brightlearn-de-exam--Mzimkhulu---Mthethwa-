/* ============================================
   1. CREATE CONFIG SSIS PACKAGE TABLE
   ============================================ */

IF OBJECT_ID('etl_log_db.dbo.config_ssis_package', 'U') IS NULL
BEGIN
    CREATE TABLE [etl_log_db].[dbo].[config_ssis_package]
    (
        [config_id] INT IDENTITY(1,1) PRIMARY KEY,
        [package_name] VARCHAR(100),
        [order] INT,
        [active] BIT
    );
END;
GO


/* ============================================
   2. CREATE LOG TABLE
   ============================================ */

IF OBJECT_ID('etl_log_db.dbo.log_table', 'U') IS NULL
BEGIN
    CREATE TABLE [etl_log_db].[dbo].[log_table]
    (
        [log_id] INT IDENTITY(1,1) PRIMARY KEY,
        [package_name] VARCHAR(100),
        [step] VARCHAR(100),
        [date] DATETIME
    );
END;
GO


/* ============================================
   3. CREATE EVENT HANDLERS TABLE
   ============================================ */

USE [etl_log_db];
GO

IF OBJECT_ID('etl_log_db.dbo.event_handlers', 'U') IS NULL
BEGIN
    CREATE TABLE [etl_log_db].[dbo].[event_handlers]
(
    [event_handler_id] INT IDENTITY(1,1) PRIMARY KEY,
    [package_name] VARCHAR(255) NOT NULL,
    [event_type] VARCHAR(50) NOT NULL,
    [date] DATETIME2(3) NOT NULL DEFAULT SYSDATETIME(),
    [error_code] INT NULL,
    [error_description] NVARCHAR(MAX) NULL,
    [source_name] VARCHAR(255) NULL,
    [execution_guid] UNIQUEIDENTIFIER NULL
);
END;
GO