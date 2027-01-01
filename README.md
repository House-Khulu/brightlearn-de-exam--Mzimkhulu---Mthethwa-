# Brightlearn Sales Data Engineering Project

## Table of Contents

- [1. Project Overview](#1-project-overview)
- [2. Project Structure](#2-project-structure)
- [3. Naming Conventions](#3-naming-conventions)
- [4. Architecture and Data Model Diagrams](#4-architecture-and-data-model-diagrams)
- [5. SQL Scripts and Implementation Workflow](#5-sql-scripts-and-implementation-workflow)
- [6. Data Quality Findings Report](#6-data-quality-findings-report)
- [7. SSIS ETL Pipeline Architecture](#7-ssis-etl-pipeline-architecture)
  - [Master ETL](#71-master-etl)
  - [Staging Sub-Master](#72-staging-sub-master)
  - [Clean Sub-Master](#73-clean-sub-master)
  - [Data Warehouse Sub-Master](#74-data-warehouse-sub-master)
  - [Stored Procedures](#75-stored-procedures)
  - [Logging and Event Handling](#76-logging-and-event-handling)
  - [SSIS Screenshots](#77-ssis-screenshots)
- [8. Technologies and Tools](#8-technologies-and-tools)
- [9. Business Questions and SQL Views](#9-business-questions-and-sql-views)
- [10. End-to-End Project Execution](#10-end-to-end-project-execution)
- [11. Security Measures](#11-security-measures)
- [12. Challenges Encountered and Solutions Implemented](#12-challenges-encountered-and-solutions-implemented)
  - [SQL Server Management Studio](#121-sql-server-management-studio-ssms)
  - [SQL Server Integration Services](#122-sql-server-integration-services-ssis)
- [13. What I Learned From This Project](#13-what-i-learned-from-this-project)
  - [Dimensional Modelling Is an Iterative Process](#131-dimensional-modelling-is-an-iterative-process)
  - [Separating Columns Does Not Necessarily Eliminate Duplicate Records](#132-separating-columns-does-not-necessarily-eliminate-duplicate-records)
  - [Breaking Down ETL Orchestration Makes Pipeline Management Easier](#133-breaking-down-etl-orchestration-makes-pipeline-management-easier)
  - [Implementing an ETL Logging Framework Is Worth the Effort](#134-implementing-an-etl-logging-framework-is-worth-the-effort)
- [14. Final Thoughts](#14-final-thoughts)
- [15. Sources of Information](#15-sources-of-information)

A complete SQL Server and SSIS data engineering solution that converts a raw Brightlearn sales CSV into staging, clean, and analytical data layers. The repository demonstrates source profiling, data-quality handling, dimensional modelling, stored-procedure-based transformations, SSIS orchestration, ETL logging, data-quality validation, and reusable business analysis.

## 1. Project Overview

The project addresses the need to consolidate transactional sales data into a reliable structure for reporting and analysis. It starts with `brightLearn_raw_data.csv`, loads it into `stg_brightlearn_sales`, applies standardisation in `clean_*` tables, and builds a snowflake-style data warehouse in `dwh_brightlearn_sales`.

The main technical objectives are:

- Preserve source records for traceability.
- Identify and document duplicates, null values, inconsistent dates, and questionable transaction amounts.
- Standardise customer, product, cashier, store, and payment information.
- Build conformed dimensions and a fact table using surrogate and date keys.
- Automate the pipeline with SSIS master and sub-master packages.
- Track package execution and capture errors in a separate logging database.
- Validate row counts, numeric measures, and referential integrity.
- Provide direct analytical queries and reusable SQL views.

### End-to-end architecture

1. **Source:** `raw_data/brightLearn_raw_data.csv`
2. **Staging / bronze:** Raw data and staging dimensions in `stg_brightlearn_sales`
3. **Clean / silver:** Standardised customer and product data in the staging database
4. **Data warehouse / gold:** Snowflake-style dimensions and `fact_sales` in `dwh_brightlearn_sales`
5. **ETL orchestration:** `brightlearn_sales_etl_pipelines` executes the package sequence
6. **Monitoring:** `etl_log_db` records package starts, completions, active package configuration, and error events
7. **Analytics:** Business-question queries and `vw_brightlearn_*` views query the warehouse

## 2. Project Structure

```text
.
|-- README.md
|-- LICENSE
|-- raw_data/
|   `-- brightLearn_raw_data.csv
|-- diagrams/
|   |-- 1.problem_statement_mind_map/
|   |-- 2.conceptual_modeling/
|   |-- 3.architectural_road_map/
|   |-- 4.medallion_architecture/
|   |-- 5.initial_dimensional_modeling(star_schema)/
|   `-- 6.final_dimensional_modeling(snowflake_schema)/
|-- sql_script/
|   |-- 0.0.0.creating_databases/
|   |-- 0.0.1.exploratory_data_analysis/
|   |-- 0.1.staging_layer/
|   |-- 1.0.clean_layer/
|   |-- 2.0.data_warehouse/
|   |-- 3.0.data_quality_validation/
|   |-- 4.0.etl_log/
|   |-- 5.0.business_questions/
|   `-- 6.0.business_views/
|-- brightlearn_sales_etl_pipelines/
|   |-- 0.0.0.master_etl.dtsx
|   |-- 0.0.staging_sub_master.dtsx
|   |-- 0.1.load_raw_data_into_stg_db.dtsx
|   |-- 0.2.create_load_stg_dim_customer.dtsx
|   |-- 0.3.create_load_stg_dim_product.dtsx
|   |-- 0.4.create_load_stg_dim_cashier.dtsx
|   |-- 0.5.create_load_stg_dim_store.dtsx
|   |-- 0.6.create_load_stg_dim_payment_method.dtsx
|   |-- 1.0.clean_sub_master.dtsx
|   |-- 1.1.create_load_clean_dim_customer.dtsx
|   |-- 1.2.create_load_clean_dim_product.dtsx
|   |-- 1.3.create_load_clean_dim_cashier.dtsx
|   |-- 1.4.create_load_clean_dim_store.dtsx
|   |-- 1.5.create_load_clean_dim_payment_method.dtsx
|   |-- 2.0.data_warehouse_sub_master.dtsx
|   |-- 2.1.create_load_dwh_dim_date.dtsx
|   |-- 2.2.create_load_dwh_dim_loyalty_tier.dtsx
|   |-- 2.3.create_load_dwh_dim_province.dtsx
|   |-- 2.4.create_load_dwh_dim_city.dtsx
|   |-- 2.5.create_load_dwh_dim_email.dtsx
|   |-- 2.6.create_load_dwh_dim_customer.dtsx
|   |-- 2.7.create_load_dwh_dim_cashier.dtsx
|   |-- 2.8.create_load_dwh_dim_store.dtsx
|   |-- 2.9.create_load_dwh_dim_payment_method.dtsx
|   |-- 2.10.create_load_dwh_dim_category.dtsx
|   |-- 2.11.create_load_dwh_dim_sub_category.dtsx
|   |-- 2.12.create_load_dwh_dim_supplier.dtsx
|   |-- 2.13.create_load_dwh_dim_product.dtsx
|   |-- 2.14.create_load_fact_sales.dtsx
|   |-- Brightlearn CSV.conmgr
|   |-- Localhost.*.conmgr
|   |-- brightlearn_sales_etl_pipelines.slnx
|   |-- brightlearn_sales_etl_pipelines.dtproj
|   |-- bin/Development/
|   `-- obj/Development/
|-- text_files/
|   |-- stg_&_clean_stored_procedures.txt
|   `-- dwh_stored_procedures.txt
|-- data_issues_report/
|   |-- brightlearn_report.md
|   `-- data_issues/
|-- security_measures/
|   |-- Security Measures.md
|   |-- sql_script/
|   `-- security_screenshots/
|-- screenshots/
|   `-- etl_screenshots/
|       |-- 0.0.staging_layer/
|       |-- 1.0.clean_layer/
|       |-- 2.0.data_warehouse_layer/
|       `-- 3.0.master_packages_&_ssms_tables/
`-- project_assessment_requirements_&_instructions/
    |-- DataEngineering_Exam.zip
    `-- data_engineering_exam/
```

### Folder responsibilities

- `raw_data/` contains the source CSV used by the SSIS flat-file source.
- `diagrams/` contains the project modelling and architecture deliverables.
- `sql_script/` contains implementation scripts organised by logical implementation layer.
- `brightlearn_sales_etl_pipelines/` contains the Visual Studio SSIS solution, packages, connection managers, and build outputs.
- `text_files/` records the stored-procedure execution lists used by the staged and warehouse ETL.
- `data_issues_report/` documents source-data issues and transformations with supporting screenshots.
- `screenshots/etl_screenshots/` demonstrates SSIS and SQL Server execution results.
- `project_assessment_requirements_&_instructions/` contains the assessment source material and raw-data copy supplied with the project.

## 3. Naming Conventions

The project primarily uses snake_case for SQL objects and descriptive lowercase filenames. Folder and implementation numbers establish a recommended implementation sequence.

### General conventions

| Convention | Repository usage |
|---|---|
| `stg` | Staging database objects, such as `stg_dim_customer` and `brightlearn_raw_data` |
| `clean` | Cleaned objects in the staging database, such as `clean_dim_customer` |
| `dwh` | Warehouse dimensions, such as `dwh_dim_customer` |
| `fact_sales` | Transaction grain and measures |
| `usp_` | Stored-procedure names, such as `usp_load_dwh_dim_customer` |
| `vw_` | Reusable business views, such as `vw_brightlearn_top_5_products_by_revenue` |
| Snake case | Columns and object names generally use `customer_first_name`, `transaction_date_key`, and `date_loaded` |
| `_key` | Surrogate or date keys, such as `customer_key` and `transaction_date_key` |
| `_status` | A data-quality or transformation classification, such as `customer_since_status` and `transaction_amount_status` |

### Numbering conventions

| Prefix / range | Meaning |
|---|---|
| `0.x` | Staging and database setup implementation |
| `1.x` | Clean/silver transformation implementation |
| `2.x` | Data warehouse dimensions, fact table, and warehouse stored procedures |
| `3.x` | Data-quality validation |
| `4.x` | ETL logging database and tables |
| `5.x` | Business questions |
| `6.x` | SQL views |

The numbers establish the intended logical data flow. They do not replace dependency checks: dimensions must be loaded before the fact table, foreign-key scripts depend on both parent and fact objects, and SSIS package configuration depends on the logging database setup.

## 4. Architecture and Data Model Diagrams

### 4.1 Problem Statement Mind Map

![Problem statement mind map](diagrams/1.problem_statement_mind_map/problem_statement_mind_map.drawio.png)

**File:** `problem_statement_mind_map.drawio.png`
The diagram captures the project problem and its major decision areas. It provides the starting context for the source, modelling, ETL, and reporting work that follows.

### 4.2 Conceptual Data Model

![Conceptual data model](diagrams/2.conceptual_modeling/conceptual_modeling.drawio.png)

**File:** `conceptual_modeling.drawio.png`
This conceptual model represents the main Brightlearn sales entities and their relationships without emphasising physical SQL Server implementation details.

### 4.3 Architectural Road Map

![Brightlearn architectural road map](diagrams/3.architectural_road_map/brightlearn_sales_architectural_roadmap.drawio.png)

**File:** `brightlearn_sales_architectural_roadmap.drawio.png`
The road map shows the planned stages from source data through staging, cleansing, warehouse construction, validation, logging, and business reporting.

### 4.4 Medallion Architecture

![Medallion architecture](diagrams/4.medallion_architecture/medallion_architecture_brightlearn_sales.drawio.png)

**File:** `medallion_architecture_brightlearn_sales.drawio.png`
This diagram distinguishes bronze/staging, silver/clean, and gold/data-warehouse responsibilities. It also connects these layers to SSIS orchestration and analytical consumption.

### 4.5 Initial Star Schema

![Initial star schema](diagrams/5.initial_dimensional_modeling%28star_schema%29/brightlearn_sales_star_schema.drawio.png)

**File:** `brightlearn_sales_star_schema.drawio.png`
The initial model uses `fact_sales` at the centre with dimensions for transaction date, customer, store, cashier, product, and payment method.

### 4.6 Final Snowflake Schema

![Final dimensional model](diagrams/6.final_dimensional_modeling%28snowflake_schema%29/brightlearn_sales_modeling.drawio.png)

**File:** `brightlearn_sales_modeling.drawio.png`

The final warehouse model normalises selected customer and product attributes into separate dimensions:

- Customer → loyalty tier, email, city, and province dimensions
- Product → category, sub-category, and supplier dimensions
- `fact_sales` → date, customer, store, cashier, product, and payment-method keys

The SSMS implementation diagram is also retained:

![SSMS snowflake schema](diagrams/6.final_dimensional_modeling%28snowflake_schema%29/ssms_snowflake_schema_diagram.png)

**File:** `ssms_snowflake_schema_diagram.png`

## 5. SQL Scripts and Implementation Workflow

### 5.1 Database and exploratory setup

The database setup script creates `stg_brightlearn_sales` and `dwh_brightlearn_sales` only when they do not already exist. The implementation also uses `etl_log_db`, created separately in the logging scripts.

The `0.0.1.exploratory_data_analysis` folder contains eight SQL scripts covering:

- Source column data types
- Transaction-date and `customer_since` values
- Customer data
- Location data
- Product data
- Payment methods
- Store data
- Numeric measures

These scripts support source profiling and are not the automated SSIS load; they identify the transformations implemented later.

### 5.2 Staging layer

The staging implementation creates and loads:

- `stg_dim_customer`
- `stg_dim_product`
- `stg_dim_cashier`
- `stg_dim_store`
- `stg_dim_payment_method`

The raw table `brightlearn_raw_data` is loaded by the SSIS raw-load package. Staging scripts create tables, use distinct or controlled CTE patterns, and invoke paired stored procedures for create/load operations.

The repository separates direct table scripts from stored-procedure scripts:

- Direct scripts are in `0.1.creating_stg_tables_and_inserting_values`
- Create/load procedures are grouped under `0.1.stg_stored_procedures`

### 5.3 Clean layer

The clean layer is implemented in `stg_brightlearn_sales` with:

- `clean_dim_customer`
- `clean_dim_product`
- `clean_dim_cashier`
- `clean_dim_store`
- `clean_dim_payment_method`

Customer transformations include `TRIM`, `UPPER`, controlled email lower-casing, `COALESCE` for unknown values, `TRY_CONVERT` for dates, and a `customer_since_status` classification. Product transformations trim and uppercase names and replace missing categories with `UNKNOWN`. The remaining dimensions are also standardised and type-adjusted.

The clean procedures are stored below `1.clean_stored_procedures`, with separate create and load procedures for each dimension.

### 5.4 Data warehouse layer

The warehouse scripts create and populate dimensions and the fact table in this functional order:

1. `dwh_dim_date`
2. `dwh_dim_loyalty_tier`
3. `dwh_dim_province`
4. `dwh_dim_city`
5. `dwh_dim_email`
6. `dwh_dim_customer`
7. `dwh_dim_cashier`
8. `dwh_dim_store`
9. `dwh_dim_payment_method`
10. `dwh_dim_category`
11. `dwh_dim_sub_category`
12. `dwh_dim_supplier`
13. `dwh_dim_product`
14. `fact_sales`

`dwh_dim_date` spans 2018-2028 and is also assigned the special key `99991231` for missing `customer_since` values. Customer and product dimensions use identity surrogate keys and join to conformed dimensions. `fact_sales` uses:

- `transaction_date_key`
- `customer_key`
- `store_key`
- `cashier_key`
- `product_key`
- `payment_method_key`

Transaction dates are accepted through three conversion styles: 103 for `DD/MM/YYYY`, 106 for `DD Mon YYYY`, and 23 for `YYYY-MM-DD`. The fact load converts measures to `DECIMAL(10,2)` where applicable and records transaction amount status as missing, invalid, zero, negative, or valid.

Foreign-key scripts are separate and must run after the relevant dimensions and fact table exist.

### 5.5 Data quality validation

Scripts in `3.0.data_quality_validation` validate:

- Source-to-fact row counts
- Numeric measure totals, including transaction amounts and inventory values
- Customer, product, store, cashier, and payment-method foreign keys

The referential-integrity queries use left joins and return orphan-key rows only if invalid relationships exist.

### 5.6 ETL logging

The `4.0.etl_log` scripts create `etl_log_db`, then create:

- `config_ssis_package`: package name, execution order, active state, and package group
- `log_table`: package and step events with timestamps
- `event_handlers`: error event details, source package/task information, and execution GUID

The insert script initially activates package names 1-25 across staging, clean, and warehouse groups. The update script adds `package_group` and assigns staging, clean, and data warehouse values.

### 5.7 Consolidated DWH data types

| Table | Column | SQL Data Type | Description |
|---|---|---|---|
| dwh_dim_date | date_key | INT | Primary key formatted as YYYYMMDD |
| dwh_dim_date | full_date | DATE | Calendar date |
| dwh_dim_date | year | INT | Calendar year |
| dwh_dim_date | quarter | INT | Quarter number |
| dwh_dim_date | month | INT | Month number |
| dwh_dim_date | month_name | VARCHAR(20) | Month name |
| dwh_dim_date | day | INT | Day of month |
| dwh_dim_date | day_name | VARCHAR(20) | Day name |
| dwh_dim_date | day_of_week | INT | SQL date-part weekday number |
| dwh_dim_date | is_weekend | BIT | Weekend indicator |
| dwh_dim_loyalty_tier | loyalty_tier_key | INT IDENTITY(1,1) | Surrogate key |
| dwh_dim_loyalty_tier | customer_loyalty_tier | VARCHAR(50) | Loyalty tier |
| dwh_dim_loyalty_tier | date_loaded | DATETIME2(0) | Load timestamp |
| dwh_dim_province | province_key | INT IDENTITY(1,1) | Surrogate key |
| dwh_dim_province | customer_province | VARCHAR(50) | Province name |
| dwh_dim_province | date_loaded | DATETIME2(0) | Load timestamp |
| dwh_dim_city | city_key | INT IDENTITY(1,1) | Surrogate key |
| dwh_dim_city | customer_city | VARCHAR(50) | City name |
| dwh_dim_city | date_loaded | DATETIME2(0) | Load timestamp |
| dwh_dim_email | email_key | INT IDENTITY(1,1) | Surrogate key |
| dwh_dim_email | customer_email | VARCHAR(250) | Customer email |
| dwh_dim_email | date_loaded | DATETIME2(0) | Load timestamp |
| dwh_dim_customer | customer_key | INT IDENTITY(1,1) | Surrogate key |
| dwh_dim_customer | city_key | INT | Foreign key to city |
| dwh_dim_customer | province_key | INT | Foreign key to province |
| dwh_dim_customer | loyalty_tier_key | INT | Foreign key to loyalty tier |
| dwh_dim_customer | email_key | INT | Foreign key to email |
| dwh_dim_customer | customer_first_name | VARCHAR(250) | Standardised first name |
| dwh_dim_customer | customer_last_name | VARCHAR(250) | Standardised last name |
| dwh_dim_customer | customer_phone | VARCHAR(50) | Formatted phone or UNKNOWN |
| dwh_dim_customer | customer_since_date_key | INT | Date key for customer start date |
| dwh_dim_customer | customer_since_status | VARCHAR(50) | Valid or missing status |
| dwh_dim_customer | date_loaded | DATETIME2(0) | Load timestamp |
| dwh_dim_cashier | cashier_key | INT IDENTITY(1,1) | Surrogate key |
| dwh_dim_cashier | cashier_name | VARCHAR(250) | Cashier name |
| dwh_dim_cashier | date_loaded | DATETIME2(0) | Load timestamp |
| dwh_dim_store | store_key | INT IDENTITY(1,1) | Surrogate key |
| dwh_dim_store | store_name | VARCHAR(250) | Store name |
| dwh_dim_store | store_city | VARCHAR(250) | Store city |
| dwh_dim_store | store_province | VARCHAR(250) | Store province |
| dwh_dim_store | store_region | VARCHAR(250) | Store region |
| dwh_dim_store | store_manager | VARCHAR(250) | Store manager |
| dwh_dim_store | date_loaded | DATETIME2(0) | Load timestamp |
| dwh_dim_payment_method | payment_method_key | INT IDENTITY(1,1) | Surrogate key |
| dwh_dim_payment_method | payment_method | VARCHAR(50) | Payment method |
| dwh_dim_payment_method | date_loaded | DATETIME2(0) | Load timestamp |
| dwh_dim_category | category_key | INT IDENTITY(1,1) | Surrogate key |
| dwh_dim_category | category | VARCHAR(250) | Product category |
| dwh_dim_category | date_loaded | DATETIME2(0) | Load timestamp |
| dwh_dim_sub_category | sub_category_key | INT IDENTITY(1,1) | Surrogate key |
| dwh_dim_sub_category | sub_category | VARCHAR(250) | Product sub-category |
| dwh_dim_sub_category | date_loaded | DATETIME2(0) | Load timestamp |
| dwh_dim_supplier | supplier_key | INT IDENTITY(1,1) | Surrogate key |
| dwh_dim_supplier | supplier | VARCHAR(250) | Supplier name |
| dwh_dim_supplier | date_loaded | DATETIME2(0) | Load timestamp |
| dwh_dim_product | product_key | INT IDENTITY(1,1) | Surrogate key |
| dwh_dim_product | category_key | INT | Foreign key to category |
| dwh_dim_product | sub_category_key | INT | Foreign key to sub-category |
| dwh_dim_product | supplier_key | INT | Foreign key to supplier |
| dwh_dim_product | product_name | VARCHAR(250) | Product name |
| dwh_dim_product | sku | VARCHAR(250) | Stock keeping unit |
| dwh_dim_product | date_loaded | DATETIME2(0) | Load timestamp |
| fact_sales | sales_key | INT IDENTITY(1,1) | Fact primary key |
| fact_sales | transaction_date_key | INT | Foreign key to date |
| fact_sales | customer_key | INT | Foreign key to customer |
| fact_sales | store_key | INT | Foreign key to store |
| fact_sales | cashier_key | INT | Foreign key to cashier |
| fact_sales | product_key | INT | Foreign key to product |
| fact_sales | payment_method_key | INT | Foreign key to payment method |
| fact_sales | transaction_amount | DECIMAL(10,2) | Transaction amount |
| fact_sales | transaction_amount_status | VARCHAR(50) | Missing, invalid, zero, negative, or valid |
| fact_sales | transaction_discount | DECIMAL(10,2) | Discount amount |
| fact_sales | unit_price | DECIMAL(10,2) | Unit selling price |
| fact_sales | cost_price | DECIMAL(10,2) | Unit cost |
| fact_sales | qty | INT | Quantity sold |
| fact_sales | line_amount | DECIMAL(10,2) | Extended line amount |
| fact_sales | stock_on_hand | INT | Inventory quantity |
| fact_sales | reorder_threshold | INT | Reorder threshold |
| fact_sales | date_loaded | DATETIME2(0) | Load timestamp |

### 5.8 Chronological SQL execution

1. Run `0.0.0.creating_databases.sql`.
2. Profile source data with the scripts under `0.0.1.exploratory_data_analysis`.
3. Create and load staging objects and procedures under `0.1.staging_layer`.
4. Create and load clean objects and procedures under `1.0.clean_layer`.
5. Create and load DWH date and dimensions in the numbered warehouse order.
6. Create and load `fact_sales`.
7. Add warehouse and fact foreign-key constraints.
8. Run scripts under `3.0.data_quality_validation`.
9. Create and populate `etl_log_db` using `4.1` through `4.4`.
10. Run business-question and view scripts in `5.0` and `6.0`.

The DWH date and independent dimensions must exist before `dwh_dim_customer` and `dwh_dim_product`. They must all exist before `fact_sales` is loaded.

## 6. Data Quality Findings Report

The full report is available at [data_issues_report/brightlearn_report.md](data_issues_report/brightlearn_report.md). It is the repository's documented record of data profiling decisions.

The assessment identified:

- **Customer missing and duplicate information:** 89 initial staging customer rows were reduced to 51 using controlled CTE sets and `UNION`; 38 duplicate or combined records were eliminated in that staging result.
- **Product missing category and duplicate product records:** 68 initial staging product rows were reduced to 44; 24 rows were eliminated, with only one category NULL remaining according to the report.
- **Customer date and text inconsistencies:** missing `customer_since` values require a special-date representation, while text fields need standardisation.
- **Transaction-date format inconsistencies:** source values use `DD/MM/YYYY`, `DD Mon YYYY`, and `YYYY-MM-DD`.
- **Negative and zero transaction amounts:** these values require classification rather than automatic deletion or replacement.
- **Source values stored as text:** monetary and numeric fields require controlled conversion for warehouse loading.

The cleaning decisions were:

- Retain source records in staging.
- Remove controlled duplicates during staging preparation.
- Replace missing non-date customer and product values with `UNKNOWN` in clean objects.
- Represent missing `customer_since` values with `9999-12-31` and classify the original missing state with `customer_since_status`.
- Standardise text through `TRIM` and `UPPER` or `LOWER` as appropriate.
- Convert dates with `TRY_CONVERT` and SQL styles 103, 106, and 23.
- Retain negative transaction amounts, classify them, and avoid silently rewriting business adjustments.
- Classify zero and invalid amounts explicitly for reporting.
- Use surrogate keys only in the DWH layer.

The report's screenshots show the CTE stages, data-type changes, standardisation, date handling, and resulting dimensions. This evidence is important for data governance because it makes source issues and transformation decisions auditable.

## 7. SSIS ETL Pipeline Architecture

The SSIS solution is `brightlearn_sales_etl_pipelines/brightlearn_sales_etl_pipelines.slnx`, built as SQL Server Integration Services project `brightlearn_sales_etl_pipelines`.

### 7.1 Master ETL

`0.0.0.master_etl.dtsx` orchestrates the complete flow.

The package:

1. Resets package `active` flags to 1.
2. Inserts `etl_started` in `log_table`.
3. Executes `0.0.staging_sub_master.dtsx`.
4. Executes `1.0.clean_sub_master.dtsx` after staging succeeds.
5. Executes `2.0.data_warehouse_sub_master.dtsx` after clean succeeds.
6. Inserts `etl_completed` in `log_table`.

Execution precedence constraints enforce staging → clean → warehouse. The package has an OnError event handler that inserts package, event, error code, error description, source name, and execution GUID information.

### 7.2 Staging Sub-Master

`0.0.staging_sub_master.dtsx` loads the raw and staging objects in package order:

1. `0.1.load_raw_data_into_stg_db.dtsx`
2. `0.2.create_load_stg_dim_customer.dtsx`
3. `0.3.create_load_stg_dim_product.dtsx`
4. `0.4.create_load_stg_dim_cashier.dtsx`
5. `0.5.create_load_stg_dim_store.dtsx`
6. `0.6.create_load_stg_dim_payment_method.dtsx`

The raw-load package uses the Brightlearn flat-file connection, truncates `brightlearn_raw_data`, and loads the CSV. The sub-master queries `config_ssis_package` for active staging rows ordered by `order`. Each subordinate is logged as started and completed; successful completion updates `active = 0` for that package.

### 7.3 Clean Sub-Master

`1.0.clean_sub_master.dtsx` controls:

1. `1.1.create_load_clean_dim_customer.dtsx`
2. `1.2.create_load_clean_dim_product.dtsx`
3. `1.3.create_load_clean_dim_cashier.dtsx`
4. `1.4.create_load_clean_dim_store.dtsx`
5. `1.5.create_load_clean_dim_payment_method.dtsx`

The clean packages execute create procedures and then load procedures, after a placeholder data-flow task. This design keeps SQL transformations in the database while SSIS controls package sequencing and logging.

### 7.4 Data Warehouse Sub-Master

`2.0.data_warehouse_sub_master.dtsx` controls packages from `2.1.create_load_dwh_dim_date.dtsx` through `2.14.create_load_fact_sales.dtsx`.

The package sequence follows parent dimensions before child dimensions and the fact table:

- Date and independent dimensions first
- Customer and product after their supporting dimensions
- `fact_sales` last

The fact package executes create, load, and foreign-key constraint procedures in precedence order. Dimension and fact loads use stored procedures that derive surrogate keys and join clean/source values to existing warehouse dimensions.

### 7.5 Stored procedures

The repository maintains procedure names in:

- [text_files/stg_&_clean_stored_procedures.txt](text_files/stg_&_clean_stored_procedures.txt)
- [text_files/dwh_stored_procedures.txt](text_files/dwh_stored_procedures.txt)

SSIS staging and clean packages execute procedures such as `usp_create_stg_dim_customer`, `usp_load_stg_dim_customer`, `usp_create_clean_dim_customer`, and `usp_load_clean_dim_customer`. Warehouse packages execute the corresponding `usp_create_dwh_*`, `usp_load_dwh_*`, and foreign-key procedures.

This separates SQL object creation/loading logic from package orchestration. The create procedure establishes the table, and the load procedure applies distinct values, joins, transformations, and rerun-safe `WHERE NOT EXISTS` logic.

### 7.6 Logging and event handling

The SSIS packages use Execute SQL Tasks to:

- Insert `package_started` rows
- Insert `package_completed` rows
- Set package `active` flags to 0 after success
- Reset all package flags to 1 before rerun
- Insert `etl_started` and `etl_completed` in the master package
- Insert error details for OnError events

The separate `etl_log_db` provides monitoring and troubleshooting across package runs. `config_ssis_package` controls which package is next; `log_table` records step timestamps; `event_handlers` records error code and description.

### 7.7 SSIS screenshots

The master and sub-master screenshots are in [screenshots/etl_screenshots/3.0.master_packages_&_ssms_tables/](screenshots/etl_screenshots/3.0.master_packages_&_ssms_tables/).

![Master ETL package](screenshots/etl_screenshots/3.0.master_packages_&_ssms_tables/7.master_etl.png)

The master screenshot demonstrates the reset/start/staging/clean/warehouse/completion sequence.

![Staging sub-master](screenshots/etl_screenshots/3.0.master_packages_&_ssms_tables/8.staging_sub_master.png)

The staging sub-master screenshot shows the staged package-execution layer.

![Clean sub-master](screenshots/etl_screenshots/3.0.master_packages_&_ssms_tables/9.clean_sub_master.png)

The clean sub-master screenshot shows clean-layer package orchestration.

![Data warehouse sub-master](screenshots/etl_screenshots/3.0.master_packages_&_ssms_tables/10.data_warehouse_sub_master.png)

The warehouse sub-master screenshot shows dimension and fact-package orchestration.

Additional screenshots demonstrate staging, clean, warehouse, active-package state, completion, and error logging:

- [0.0 staging screenshots](screenshots/etl_screenshots/0.0.staging_layer/)
- [1.0 clean screenshots](screenshots/etl_screenshots/1.0.clean_layer/)
- [2.0 warehouse screenshots](screenshots/etl_screenshots/2.0.data_warehouse_layer/)
- [ETL logging screenshots](screenshots/etl_screenshots/3.0.master_packages_&_ssms_tables/)

## 8. Technologies and Tools

| Technology | Role |
|---|---|
| Microsoft SQL Server | Hosts staging, warehouse, and ETL logging databases |
| SQL Server Management Studio | Used to create databases, run scripts, inspect tables, constraints, and results |
| T-SQL | Implements profiling, transformations, dimensions, fact loading, validation, procedures, and views |
| SQL Server Integration Services | Automates flat-file ingestion and package orchestration |
| Visual Studio | Hosts the `.dtproj`/`.slnx` SSIS solution |
| Stored procedures | Separate reusable SQL logic from package control |
| CSV / flat-file connection | Provides the source-data input to SSIS |
| Git and GitHub | Repository version control and technical documentation hosting |
| Markdown | README, data-quality report, and repository documentation |

## 9. Business Questions and SQL Views

The business-question script is [sql_script/5.0.business_questions/5.business_questions.sql](sql_script/5.0.business_questions/5.business_questions.sql). It answers:

1. Top five products by revenue for January-June 2024.
2. Monthly revenue by store for January-June 2024.
3. Month-over-month revenue growth across stores.
4. Top 10 identifiable loyalty customers ranked by total spend.
5. Identifiable loyalty customers with no purchase since 28 April 2024.
6. Average transaction value by loyalty tier.
7. Quantity sold by category and store.
8. Store-product combinations below reorder threshold as of 30 June 2024.

The project provides eight corresponding `dbo.vw_brightlearn_*` views in `sql_script/6.0.business_views`:

| Script | View | Business use |
|---|---|---|
| `6.1...` | `vw_brightlearn_top_5_products_by_revenue` | Product revenue ranking |
| `6.2...` | `vw_brightlearn_monthly_revenue_per_store` | Store monthly revenue |
| `6.3...` | `vw_brightlearn_monthly_revenue_growth` | Revenue trend and growth classification |
| `6.4...` | `vw_brightlearn_top_10_loyalty_customers` | Customer spend ranking |
| `6.5...` | `vw_brightlearn_customer_winback_campaign` | Win-back candidate identification |
| `6.6...` | `vw_brightlearn_average_transaction_by_loyalty_tier` | Loyalty-tier transaction comparison |
| `6.7...` | `vw_brightlearn_quantity_sold_per_category_store` | Category quantity by store |
| `6.8...` | `vw_brightlearn_inventory_reorder_alerts` | Stock replenishment alerts |

The views reuse the same joins and aggregations as the warehouse questions, making the metrics easier to query consistently.

## 10. End-to-End Project Execution

### Prerequisites

- SQL Server instance available for the local connection names used by the project.
- `raw_data/brightLearn_raw_data.csv` available at the configured SSIS flat-file path.
- SSIS project opened with `brightlearn_sales_etl_pipelines.slnx` or `brightlearn_sales_etl_pipelines.dtproj`.
- Required database names created or permitted to be created by the scripts.
- Appropriate permissions to create databases, tables, procedures, foreign keys, and views.

### Initial SQL setup

1. Execute the database creation script.
2. Run EDA scripts and review the data-quality report.
3. Create staging and clean objects and procedures.
4. Create the ETL logging database and tables.
5. Create warehouse objects and procedures.
6. Add foreign keys.
7. Run validation and business scripts.

### Automated SSIS execution

1. Run `0.0.0.master_etl.dtsx`.
2. Master ETL resets all package `active` flags to 1.
3. The staging sub-master loads raw data and staging dimensions.
4. Each successful staging package is timestamped and marked inactive.
5. The clean sub-master creates and loads clean dimensions.
6. The warehouse sub-master creates/loads date and dimensions, then loads the fact table.
7. Each sub-master sets its completed package flags inactive.
8. The master inserts `etl_completed`.
9. On error, OnError handlers write details to `event_handlers`.

The implemented dependency is:

```text
Raw CSV
  -> brightlearn_raw_data
  -> staging dimensions
  -> clean dimensions
  -> warehouse dimensions
  -> fact_sales
  -> validation / views / business queries
```

## 11. Security Measures

SQL Server security controls limit database access, protect sensitive customer fields, and prevent lower-privilege users from changing or deleting warehouse objects.

[Read the in-depth Security Measures documentation](security_measures/Security%20Measures.md)

---

## 12. Challenges Encountered and Solutions Implemented

Throughout the development of this project, I encountered several technical challenges while working with SQL Server Management Studio (SSMS) and SQL Server Integration Services (SSIS). These challenges required investigation, troubleshooting, and adjustments to the ETL pipeline and data warehouse architecture.

The following tables summarise the main issues encountered and the solutions implemented.

### 12.1 SQL Server Management Studio (SSMS)

| No. | Challenges Encountered | Solutions Implemented |
|---|---|---|
| 1 | **Duplicate records in staging dimensions:** Initially, I assumed that separating `customer_email` and `category` from their respective customer and product dimensions would resolve the duplication problem. However, this did not address the underlying issue. I discovered the problem during the fact table load, where the expected 5,000 records increased due to duplicate records in the staging dimensions. | Conducted an in-depth investigation of the staging data and identified duplicate records before proceeding to the next ETL layer. Implemented Common Table Expressions (CTEs) to identify, filter, and eliminate duplicates, ensuring that the dimensional data was suitable for subsequent transformations and fact table loading. |
| 2 | **Data type conversion errors:** The fact table ETL encountered SQL Server error `Msg 245` when converting `VARCHAR` transaction amounts (for example, `398.99`) into numeric values. The issue was caused by incompatible source and destination data types. | Reviewed the source and destination data types and used `TRY_CONVERT()` to handle numeric conversions safely. Ensured that monetary values were loaded into `DECIMAL(10,2)` rather than `INT` to preserve decimal precision. |
| 3 | **Foreign key and date dimension inconsistencies:** Customer records containing missing or invalid dates created challenges when referencing the date dimension through foreign key relationships. | Introduced a default unknown-date record (`9999-12-31`) in the date dimension, using `99991231` as its surrogate key. Missing or invalid customer dates were mapped to this record to ensure consistent date-key handling and maintain referential integrity between the dimension tables. |

### 12.2 SQL Server Integration Services (SSIS)

| No. | Challenges Encountered | Solutions Implemented |
|---|---|---|
| 1 | **Flat File Source connection errors:** SSIS returned error `0xC0209084` when processing source CSV files. This was related to inconsistencies in the Flat File Connection Manager configuration and the metadata expected by the SSIS components. | Reviewed the Flat File Connection Manager configurations, including column delimiters, data types, column widths, and metadata consistency between the source files and SSIS components. |
| 2 | **ETL execution order and package dependencies:** Individual ETL packages needed to execute in the correct sequence across the staging, cleaning, and data warehouse layers. Managing these dependencies individually made orchestration more complicated. | Implemented a master ETL package responsible for orchestrating separate sub-master packages for each ETL layer. Used Execute Package Tasks and a configuration table (`config_ssis_package`) to manage package execution order and activation dynamically. |
| 3 | **ETL execution logging and duplicate log entries:** Logging across the master and sub-master packages initially produced duplicate execution records, making it difficult to track package executions accurately. | Implemented a central logging database (`etl_log_db`) and a configuration-driven logging approach. Introduced package-level `package_started` and `package_completed` records and refined the package activation and reset logic to prevent unintended duplicate executions. |
| 4 | **Event Handler logging failures:** Initially, using the existing logging table to capture execution errors resulted in insert-definition issues, making error tracking difficult. | Created a dedicated `event_handlers` table within the existing `etl_log_db` database. Configured `OnError` event handlers and implemented parameterised OLE DB inserts to capture error codes, error descriptions, source names, and relevant package information. |

---

## 13. What I Learned From This Project

This project provided an opportunity to apply theoretical data engineering concepts in a practical environment. More importantly, it challenged some of my initial assumptions and helped me understand that data engineering involves continuous investigation, refinement, and problem-solving.

The following are some of my key takeaways:

### 13.1 Dimensional Modelling Is an Iterative Process

Initially, I assumed that once a dimensional model was designed and implemented, it would remain final. However, I learned that dimensional models may need to be refined as data inconsistencies and new requirements are discovered.

This was evident in my project, where I initially designed a Star Schema before refining the model into a Snowflake Schema to accommodate changes in the dimensional structure.

### 13.2 Separating Columns Does Not Necessarily Eliminate Duplicate Records

I initially thought that separating certain attributes into their own dimensions would automatically resolve duplication. However, I learned that identifying and eliminating duplicates requires proper data investigation and transformation logic.

I also gained a better understanding of how SQL techniques such as `WHERE` clauses, Common Table Expressions (CTEs), and `UNION` can be used to filter, organise, and combine datasets effectively.

### 13.3 Breaking Down ETL Orchestration Makes Pipeline Management Easier

Initially, I was uncertain whether introducing separate sub-master packages for each ETL layer, orchestrated by a single master package, would be practical.

After implementing this architecture, I realised that separating the execution responsibilities makes the ETL pipeline easier to manage, troubleshoot, and maintain. It also provides a more organised approach to handling package dependencies and execution sequences.

### 13.4 Implementing an ETL Logging Framework Is Worth the Effort

Introducing a dedicated logging database (`etl_log_db`) and implementing package-level execution logging and event handlers initially seemed complicated.

However, working through the implementation helped me understand the importance of monitoring ETL executions, tracking failures, and maintaining execution history. I also gained practical experience in configuring SSIS event handlers, parameterised database inserts, and configuration-driven package execution.

---

## 14. Final Thoughts

Overall, this project has significantly expanded my understanding of data engineering and the processes involved in building an ETL pipeline and data warehouse.

Beyond learning how to use SQL Server and SSIS, I gained practical experience in troubleshooting data quality issues, designing dimensional models, implementing ETL orchestration, managing package dependencies, and building an execution logging framework.

One of my biggest takeaways is that data engineering is a continuous learning process. There is always something new to discover, improve, and implement.

I have also realised that practical experience plays an important role in developing technical skills. The more projects I undertake, the more exposure I gain to real-world challenges and the better I become at solving them.

---

## 15. Sources of Information

The following resources and YouTube tutorials assisted me during the development of this project:

| No. | Resource | Topic |
|---|---|---|
| 1 | [YouTube Tutorial](https://youtu.be/PiMlUjQP-JM) | Storing phone numbers as text |
| 2 | [YouTube Tutorial](https://youtu.be/-YBvfaygWO8) | Making project parameters dynamic |
| 3 | [YouTube Tutorial](https://youtu.be/xsBJkozBgb4) | Calculating Month-over-Month Revenue |
| 4 | [YouTube Tutorial](https://youtu.be/KeZUSkizD0k) | Variables and Parameters in SSIS |
| 5 | [YouTube Tutorial](https://youtu.be/cqw1Ce28FUs) | Foreach Loop Container |
| 6 | [YouTube Tutorial](https://youtu.be/37CbNV-xxAI) | Logging the start and end times of SSIS package executions |
| 7 | [YouTube Tutorial](https://youtu.be/KRXrxANuHnc) | Dynamic data masking |

These resources provided additional guidance and helped me understand and implement various concepts during the development process.
