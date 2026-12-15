/* =========================================================================
   CREATE Fact Sales Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : dwh_brightlearn_sales
   Schema   : dbo
   ========================================================================= */

IF OBJECT_ID('[dwh_brightlearn_sales].[dbo].[fact_sales]','U') IS NULL
BEGIN

    CREATE TABLE [dwh_brightlearn_sales].[dbo].[fact_sales] (

        [sales_key] INT IDENTITY(1,1) NOT NULL,

        ---------------------
        -- Date Foreign Key
        ---------------------

        [transaction_date_key] INT NULL,
        
        -------------------------
        -- Dimension Foreign Keys
        -------------------------

        [customer_key] INT NULL,
        [store_key] INT NULL,
        [cashier_key] INT NULL,
        [product_key] INT NULL,
        [payment_method_key] INT NULL,

        ------------
        -- Measures
        ------------
        [transaction_amount] DECIMAL (10,2),
        [transaction_amount_status] VARCHAR (50),
        [transaction_discount] DECIMAL (10,2),
        [unit_price] DECIMAL (10,2),
        [cost_price] DECIMAL (10,2),
        [qty] INT,
        [line_amount] DECIMAL (10,2),
        [stock_on_hand] INT,
        [reorder_threshold] INT,
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()

         CONSTRAINT [pk_sales] 
            PRIMARY KEY (sales_key),
        

    );
    END;


/* =========================================
   INSERT INTO FACT SALES (SAFE RERUN)
   =======================================*/

WITH cte_fact_sales AS
(
    SELECT

        -- Transaction Date Key
        CONVERT(
            INT,
            CONVERT(
                CHAR(8),
                COALESCE(
                    TRY_CONVERT(DATE, r.transaction_date, 103),
                    TRY_CONVERT(DATE, r.transaction_date, 106),
                    TRY_CONVERT(DATE, r.transaction_date, 23)
                ),
                112
            )
        ) AS transaction_date_key,

        d.customer_key,
        s.store_key,
        c.cashier_key,
        pr.product_key,
        p.payment_method_key,

        -- Transaction Amount
        TRY_CONVERT(DECIMAL(10,2), r.transaction_amount)
            AS transaction_amount,

        -- Transaction Amount Status
        CASE
            WHEN r.transaction_amount IS NULL
                THEN 'MISSING'

            WHEN TRY_CONVERT(DECIMAL(10,2), r.transaction_amount) IS NULL
                THEN 'INVALID AMOUNT'

            WHEN TRY_CONVERT(DECIMAL(10,2), r.transaction_amount) = 0
                THEN 'ZERO AMOUNT'

            WHEN TRY_CONVERT(DECIMAL(10,2), r.transaction_amount) < 0
                THEN 'NEGATIVE AMOUNT'

            ELSE 'VALID'
        END AS transaction_amount_status,

        TRY_CONVERT(DECIMAL(10,2), r.transaction_discount)
            AS transaction_discount,

        TRY_CONVERT(DECIMAL(10,2), r.unit_price)
            AS unit_price,

        TRY_CONVERT(DECIMAL(10,2), r.cost_price)
            AS cost_price,

        r.qty,

        TRY_CONVERT(DECIMAL(10,2), r.line_amount)
            AS line_amount,

        r.stock_on_hand,
        r.reorder_threshold

    FROM [stg_brightlearn_sales].[dbo].[brightLearn_raw_data] r

    INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_customer] d
        ON COALESCE(TRIM(UPPER(r.customer_first_name)), 'UNKNOWN')
            = d.customer_first_name
        AND COALESCE(TRIM(UPPER(r.customer_last_name)), 'UNKNOWN')
            = d.customer_last_name

    INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_store] s
        ON TRIM(UPPER(r.store_name)) = s.store_name

    INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_cashier] c
        ON TRIM(UPPER(r.cashier_name)) = c.cashier_name

    INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_product] pr
        ON TRIM(UPPER(r.product_name)) = pr.product_name
        AND TRIM(UPPER(r.sku)) = pr.sku

    INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_payment_method] p
        ON TRIM(UPPER(r.payment_method)) = p.payment_method
)

INSERT INTO [dwh_brightlearn_sales].[dbo].[fact_sales]
(
    transaction_date_key,
    customer_key,
    store_key,
    cashier_key,
    product_key,
    payment_method_key,
    transaction_amount,
    transaction_amount_status,
    transaction_discount,
    unit_price,
    cost_price,
    qty,
    line_amount,
    stock_on_hand,
    reorder_threshold
)

SELECT
    src.transaction_date_key,
    src.customer_key,
    src.store_key,
    src.cashier_key,
    src.product_key,
    src.payment_method_key,
    src.transaction_amount,
    src.transaction_amount_status,
    src.transaction_discount,
    src.unit_price,
    src.cost_price,
    src.qty,
    src.line_amount,
    src.stock_on_hand,
    src.reorder_threshold

FROM cte_fact_sales src

WHERE NOT EXISTS
(
    SELECT 1

    FROM [dwh_brightlearn_sales].[dbo].[fact_sales] f

    WHERE
        f.transaction_date_key = src.transaction_date_key
        AND f.customer_key = src.customer_key
        AND f.store_key = src.store_key
        AND f.cashier_key = src.cashier_key
        AND f.product_key = src.product_key
        AND f.payment_method_key = src.payment_method_key
        AND f.transaction_amount = src.transaction_amount
        AND f.transaction_discount = src.transaction_discount
        AND f.unit_price = src.unit_price
        AND f.cost_price = src.cost_price
        AND f.qty = src.qty
        AND f.line_amount = src.line_amount
        AND f.stock_on_hand = src.stock_on_hand
        AND f.reorder_threshold = src.reorder_threshold
);


------------------
-- View Fact Sales
------------------

SELECT * FROM [dwh_brightlearn_sales].[dbo].[fact_sales];
