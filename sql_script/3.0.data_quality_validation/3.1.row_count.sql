----------------------------------------------------------------------------------------
-- Comparing the number of records in source against the number of records in FACT SALES
----------------------------------------------------------------------------------------

-- Expected Results : 5000 rows from both tables

SELECT 
		(SELECT COUNT(*) 
	FROM [dwh_brightlearn_sales].[dbo].[fact_sales]
	) AS fact_row_count,



	(SELECT COUNT(*) 
	FROM [stg_brightlearn_sales].[dbo].[brightlearn_raw_data]
	) AS source_row_count;

