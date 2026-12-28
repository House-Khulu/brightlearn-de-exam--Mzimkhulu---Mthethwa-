
## Brightlearn Sales Data Engineering Project Report
 

The purpose of this report is to document the data quality issues identified during the initial investigation and profiling of the Brightlearn Sales source data.

Before implementing the Extract, Transform, and Load (ETL) process, the source data was examined to identify inconsistencies, missing values, duplicate records, invalid values, and other potential data integrity issues.

The findings informed the data cleaning and transformation decisions implemented across the staging, clean, and data warehouse layers.

The objective was to improve data reliability while preserving meaningful business information and ensuring that the resulting data warehouse could support accurate business reporting and analysis.

----

### Dealing With The Issues On The Staging Layer(Bronze) 

### 1. Data Quality Findings on Customer Dimension

The following issues were identified during source data investigation.

#### Missing Customer Information And Duplicate Customer Records

#### The Below Screenshot Shows The Initial Staging Customer Dimension Before Dealing With Duplication :  
![Initial staging customer dimension](./data_issues/0.1.stg_dim_customer.png)

**Problem:**

Some customer records contained NULL values in important customer attributes, particularly customer names and contact information.

Duplicate customer information was identified during customer data preparation. Multiple records could contain the same customer email address, making email an unsuitable candidate for uniquely identifying customers.

---

**Resolution decision:**

#### The Below Screenshots Shows The Steps In Resolving The Issues Using The CTEs to Extract Duplicates From The Staging Dimension Customer :

#### CTE 1 : This Extracts Records Where customer_email IS NOT NULL
![CTE1 Records WHERE customer_email IS NOT NULL](./data_issues/0.1.stg_dim_cust_cte1.png)

---

#### CTE 2 : This Extracts Records Where All Customer Columns are NULL
![CTE2 Records WHERE ALL CUSTOMER COLUMNS ARE NULL](./data_issues/0.1.stg_dim_cust_cte2.png)

---

#### CTE 3 : This Extracts Records WHERE customer_email IS NULL
![CTE3 Records WHERE customer_email IS NULL](./data_issues/0.1.stg_dim_cust_cte3.png)

---

#### CTE 4: This Combines All Three CTE Results
![CTE4 Combine All Three CTE Results](./data_issues/0.1.stg_dim_cust_combined_ctes.png)

---

#### Final Results After Combining The Three CTEs : UNION was preferred over UNION ALL to avoid duplication of records
![Results](./data_issues/0.1.stg_dim_cust_finalized.png) 

- The use of the four CTEs turned out to be useful as the dupliactes values were dealt with and **the number of rows were reduced from 89 to 51, meaning 38 rows were eliminated**

- On the Clean Layer, The NULL values were replaced with 'UNKNOWN' value to allow for Data Analysis and Reporting

----

### 2. Data Quality Findings on Product Dimension

#### Missing Category Information And Duplicate Category Records

#### Like the **customer dimension**, but here the **category column** was causing duplicates on the Product Dimension. I also used the CTEs to deal with the issue.

#### The Below Screenshot Shows The Initial Staging Product Dimension Before Dealing With Duplication :  
![Initial Staging Product Dimension](./data_issues/0.2.stg_dim_prod_init.png)

**Problem:**

The category records contained NULL values and duplicate values were identified during product data preparation. Multiple records could contain the same product names, making category column an unsuitable candidate for uniquely identifying products.

**Resolution decision:**

#### The Below Screenshots Shows The Steps In Resolving The Issues Using The CTEs to Extract Duplicates From The Staging Dimension Product :

#### CTE 1 : This Extracts Records WHERE category IS NOT NULL
![CTE1 Records WHERE category IS NOT NULL](./data_issues/0.2.stg_dim_prod_cte1.png)

---

#### CTE 2 : This Extracts Records WHERE category IS NULL
![CTE2 Records WHERE category IS NULL](./data_issues/0.2.stg_dim_prod_cte2.png)

---

#### CTE 3 : This Combines Both CTE Results
![Combines Both CTE Results](./data_issues/0.2.stg_dim_prod_cte_combine.png)

---

#### Final Results After Combining Both CTEs : UNION was preferred over UNION ALL to avoid duplication of records
![Final Results](./data_issues/0.2.stg_dim_prod_final.png)

- The use of the three CTEs turned out to be useful as the dupliactes values were dealt with and **the number of rows were reduced from 68 to 44, meaning 24 rows were eliminated**

- From the duplication records and after applying the CTEs, there was ONLY one NULL value found on the **catgeory column**

- On the Clean Layer, The NULL values were replaced with the 'UNKNOWN' value to allow for Data Analysis and Reporting

---

### Dealing With The Transformations On The Clean Layer(Silver) 

### 3. Customer Dimension

#### The Screenshot Below Shows The Implemenation Of Data Types For the Clean Customer Dimension:
![Table Creation](./data_issues/1.0.cust_data_types.png)

**The original data types mostly were NVARCHAR from the Source Data, I decided to change most of them to VARCHAR :**

- customer_first_name from NVARCHAR to VARCHAR
- customer_last_name from NVARCHAR to VARCHAR
- customer_email from NVARCHAR to VARCHAR
- customer_phone from INT to VARCHAR - This was done to accommodate the replaced NULL value 'UNKNOWN' and for Standard formatting later on Data Warehouse Layer
- customer_email from NVARCHAR to VARCHAR
- customer_city from NVARCHAR to VARCHAR
- customer_province from NVARCHAR to VARCHAR
- customer_loyalty_tier from NVARCHAR to VARCHAR
- customner_since from DATETIME to DATE
- customer_since_status - I introduced this column so that it monitors the customer_since column especially on the Transformation done below
- Audit Column date_loaded as DEFAULT GETDATE()

---

#### The Screenshot Below Shows The Transformation Used On The Customer Dimension Using A CTE :
![Transformation](./data_issues/1.1.customer_transformation.png)

**On the Dimension Customer the following transformations were introduced :**
- UPPER - Converts records to uppercases 
- TRIM - to remove unwanted spaces
- COALESCE - to replace NULLS with 'UNKNOWN' on NON-DATE Columns and COALESCE on customer_since to replace NULLs with the **Special Date Far-In-The-Future '9999-12-31'**, because this is a DATE column, I could not replace it with the 'UNKNOWN'
- TRY_CONVERT - to ensure during the replacement of NULLs on the customer_since column, no error is encountered when running the data pipeline
- CASE statement on the customer-since_status column - to categorize the records on customer_since as 'MISSING' if IS NULL(the very NULLS that were replaced by '9999-12-31') and the rest as 'VALID' date records.

**The use of the CTE ensures that the transformation is defined once in the SELECT STATEMENT and then in the SUBQEURY the Comparison of colunms only references the transformed columns from the CTE query**

---

#### The Screenshot Below Shows The Outcome Of The Clean Customer Dimension:
![Outcome](./data_issues/1.2.customer_outcome.png)


---



### 4. Product Dimension

#### The Screenshot Below Shows The Implemenation Of Data Types For the Clean Product Dimension:
![Outcome](./data_issues/1.3.prod_data_type.png)

- product_name from NVARCHAR to VARCHAR
- category from NVARCHAR to VARCHAR
- sub_category from NVARCHAR to VARCHAR
- sku from NVARCHAR to VARCHAR
- supplier from NVARCHAR to VARCHAR
- Audit Column date_loaded as DEFAULT GETDATE()

---


#### The Screenshot Below Shows The Transformation Used On The Product Dimension Using A CTE And Its Outcome After Transformation :
![CTE](./data_issues/1.4.prod_cte_outcome.png)

**On the Product Dimension the following transformations were introduced :**
- UPPER - Converts records to uppercases 
- TRIM - to remove unwanted spaces
- COALESCE - to replace NULL with 'UNKNOWN'


**The rest of the Dimensions, did not have much issues to deal with. I just changed their data types from NVARCHAR to VARCHAR, then applied UPPER amd TRIM functions.**

---

### Dealing With The Issues And Transformations On Data Warehouse Layer(Gold) 

#### The Screenshot Below Shows The Code Used To Create And Insert Values Into The Dimension Date :
![Dimension Date](./data_issues/2.0.dim_date.png)

**This Dimension Date acts as a Role-Playing Dimension that References customer_since and transaction_date. This is good for Reporting and In-Depth Analysis**

- The date ranges from 2018 to 2028. This was to accommodate the customer_since column and gave it an extra 4 years span despite the source data, specifically the transaction_date ends in 2024.

---

#### The Sceenshot Below Shows The Implemened Special Date 9999-12-31 That Was Introduced Due To The NULLS From The customers_since column :
![Special Date](./data_issues/2.1.dim-date_special_date.png)

**I separately inserted it apart from the Date Dimension main query to avoid unneccessary confusions.**

---

#### The Sceenshot Below Shows The Records Inserted Into The Date Dimension Together With The Special Date :
![Records](./data_issues/2.2.dim-date-sp_insert.png)

---

Dealing With The Issues On The Data Warehouse Layer(Gold)

#### I only introduced the **Surrogate Keys** of all the dimension tables on the Data Warehouse Layer because the Data Warehouse needs to manage its own relationships, historical records, and integration independently of the source systems.

### 5. Customer Dimension

#### The Screenshots Below Shows The Transformation And The Outcome Implemented to Standardize customer_phone Column and Convert customer_since Column Into a customer_since_date_key:
![Transformation](./data_issues/2.3.cust_std.png) 
--
![Outcome](./data_issues/2.4.cust_final.png)

- I used the STUFF fucntion to standardize and format the customer_phone into '081-234-5678' format for readability and easier access.
- I then converted the customer_since column from a DATE to KEY to be able to reference the Date Dimension and  to allow for further Analysis and Reporting in terms of customer engagements and customer behaviour
- Notice my second screenshot contains Foreign Keys that References customer dimension because I modeled my dimensions from star schema to snowflake schema. This allows for Normalized architecture and reduces redundancy.


### 6. Product Dimension

#### Just like the Customer Dimension, The Product Dimension Was Also Normalized Into A Snowflake Schema With Its Relevant Foreign Keys. The Outcome Is Shown On The Screenshot Below:
![Outcome](./data_issues/2.5.prod_final.png)

---

### 7. Transaction Date Column

#### Issue : Inconsistencies In Date Formattiing

#### The source data consisted of the following date formats
- 11/05/2024 format being DD/MM/YYYY
- 24 Apr 2024 format being DD MM YYYY
- 2024-03-16 format being YYYY-MM-DD

#### Resolution Applied :


#### The best approach was to convert these values into SQL Server's DATE data type rather than just changing how the strings look.
![Resolution](./data_issues/2.6.trans_date_key.png)

- Using TRY_CONVERT() in SQL Server - TRY_CONVERT() is useful in ETL because it returns NULL instead of throwing a conversion error when a value cannot be converted.
- 106 Style converts this type of date format (24 Apr 2024) into standardized format '2024-04-24'
- 103 Style converts this type of date format (11/05/2024) into standardized date format '2024-05-11'
- 23 Style converts this type of date format (2024-03-16) into standardized date format '2024-03-16'
- Lastly, after standardizing the dates I further converted the transaction_date into transaction_date_key so that it can reference the Date Dimension to allow for easier Reporting and Analysis.

#### The Screenshot Below Shows The Outcome Of The Formatted Dates:
![Formatted](./data_issues/2.7.trans_final.png)

---


#### Issue 3: Negative And Zero Transaction Amounts

**Problem:**

The transaction amount field contained values requiring validation, including zero amounts and negative amounts.

These values could affect revenue calculations and transaction reporting if treated as valid sales without further investigation.

The source transaction amount was also stored as a VARCHAR field, requiring data type conversion before loading into the fact table.


**Resolution decision:**

- Transaction amounts were converted into the appropriate DECIMAL data type.
- Zero amounts were classified as ZERO_AMOUNT.
- Negative amounts were classified as NEGATIVE_AMOUNT.
- Valid positive amounts were classified as VALID_AMOUNT.
- Negative values were retained rather than automatically converted to zero or deleted, as they represented legitimate business adjustments or reversals.

**This approach preserves the original business information while making questionable transactions identifiable during analysis.**

---

###  Data Quality Management Decisions

The following principles guided the data cleaning and transformation process:

1. **Preservation of source data:** Original source records were retained in the staging layer to maintain traceability.
2. **Controlled deduplication:** Duplicate records were investigated before removal.
3. **Consistent missing-value handling:** Missing and unknown values were handled consistently across the data warehouse.
4. **Data type validation:** Fields were converted into appropriate SQL Server data types before being loaded into the data warehouse.
5. **Business-rule preservation:** Negative and zero transaction amounts were retained and classified rather than automatically discarded.
6. **Dimensional modelling:** Surrogate keys were introduced to improve data integrity and support relationships between dimensions and fact tables.

###  Conclusion

The source data investigation identified several data quality challenges that required attention before the implementation of the data warehouse.

The issues included missing customer information, duplicate customer records, mduplicate product records, and questionable transaction amounts.

Rather than applying indiscriminate data removal, decisions were made based on the potential business meaning and impact of each issue.

The resulting cleaning and transformation processes improved consistency, supported referential integrity, and established a more reliable foundation for business intelligence and reporting.

This investigation demonstrates the importance of data profiling and quality assessment as fundamental steps in building a reliable data engineering pipeline.