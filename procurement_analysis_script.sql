-- PHASE 1 - CREATE DATABASE

-- Step 1. Create a database
CREATE DATABASE procurement_analysis;
-- Step 2. Select the database
USE procurement_analysis;

-- PHASE 2 - IMPORT THE ORIGINAL CSV

-- Step 3. Create the staging table
CREATE TABLE procurement_stage (
    PO_ID VARCHAR(50),
    Supplier VARCHAR(100),
    Order_Date VARCHAR(50),
    Delivery_Date VARCHAR(50),
    Item_Category VARCHAR(100),
    Order_Status VARCHAR(50),
    Quantity VARCHAR(50),
    Unit_Price VARCHAR(50),
    Negotiated_Price VARCHAR(50),
    Defective_Units VARCHAR(50),
    Compliance VARCHAR(50)
);
-- Step 4. Import the CSV to the procurement_stage
-- Step 5. Verify if the imported records are complete
SELECT COUNT(*) AS total_records
FROM procurement_stage;

-- PHASE 3 - CONVERT DATA TYPES AND HANDLE MISSING VALUES

-- Step 6. Create the table with accurate data types
CREATE TABLE procurement_raw (
    PO_ID VARCHAR(20),
    Supplier VARCHAR(100),
    Order_Date DATE,
    Delivery_Date DATE,
    Item_Category VARCHAR(100),
    Order_Status VARCHAR(50),
    Quantity INT,
    Unit_Price DECIMAL(10,2),
    Negotiated_Price DECIMAL(10,2),
    Defective_Units INT,
    Compliance VARCHAR(10)
);
-- Step 7. Check decimal formatted quantities
SELECT
    Quantity,
    Defective_Units
FROM procurement_stage
WHERE
    Quantity REGEXP '[.]'
    OR Defective_Units REGEXP '[.]';
SELECT
    'Quantity' AS column_name,
    Quantity AS value
FROM procurement_stage
WHERE Quantity REGEXP '[.]'
AND CAST(Quantity AS DECIMAL(10,2))
    <> FLOOR(CAST(Quantity AS DECIMAL(10,2)))

UNION ALL

SELECT
    'Defective_Units',
    Defective_Units
FROM procurement_stage
WHERE Defective_Units REGEXP '[.]'
AND CAST(Defective_Units AS DECIMAL(10,2))
    <> FLOOR(CAST(Defective_Units AS DECIMAL(10,2)));
# no fractional quantities were detected, they're all whole numbers
-- Step 8. Transfer and transfer the staging data
INSERT INTO procurement_raw
SELECT
    NULLIF(TRIM(PO_ID), ''),
    NULLIF(TRIM(Supplier), ''),
    STR_TO_DATE(NULLIF(TRIM(Order_Date), ''), '%Y-%m-%d'),
    STR_TO_DATE(NULLIF(TRIM(Delivery_Date), ''), '%Y-%m-%d'),
    NULLIF(TRIM(Item_Category), ''),
    NULLIF(TRIM(Order_Status), ''),

    CAST(
        CAST(NULLIF(TRIM(Quantity), '') AS DECIMAL(10,2))
        AS UNSIGNED
    ),

    CAST(NULLIF(TRIM(Unit_Price), '') AS DECIMAL(10,2)),

    CAST(NULLIF(TRIM(Negotiated_Price), '') AS DECIMAL(10,2)),

    CAST(
        CAST(NULLIF(TRIM(Defective_Units), '') AS DECIMAL(10,2))
        AS UNSIGNED
    ),

    NULLIF(TRIM(Compliance), '')

FROM procurement_stage;  
-- Step 9. Verify the transfer if accurate count of records
SELECT COUNT(*) AS total_records
FROM procurement_raw;
SELECT
    SUM(Delivery_Date IS NULL) AS missing_delivery_dates,
    SUM(Defective_Units IS NULL) AS missing_defective_units
FROM procurement_raw;
# missing_delivery_dates: 87
# missing_defective_units: 136
# procurement_raw table has been converted into a properly typed table, with correct data types, and with empty cells represented as NULL.

-- PHASE 4 - CHECK DATA QUALITY

-- Step 10. Check for duplicate purchase order IDs
SELECT
    PO_ID,
    COUNT(*) AS duplicate_count
FROM procurement_raw
GROUP BY PO_ID
HAVING COUNT(*) > 1;
-- Step 11. Check negative numerical values
SELECT *
FROM procurement_raw
WHERE
    Quantity < 0
    OR Unit_Price < 0
    OR Negotiated_Price < 0
    OR Defective_Units < 0;
-- Step 12. Check negotiated price
SELECT *
FROM procurement_raw
WHERE Negotiated_Price > Unit_Price;
-- Step 13. Check defective units againts quantity
SELECT *
FROM procurement_raw
WHERE Defective_Units > Quantity;
-- Step 14. Check invalid delivery dates
SELECT
    PO_ID,
    Order_Date,
    Delivery_Date
FROM procurement_raw
WHERE Delivery_Date < Order_Date;
# PO-00101	2022-02-27	2022-02-22 (delivery date is earlier than order date)
SELECT *
FROM procurement_raw
WHERE PO_ID = 'PO-00101';
# I decided not to change the data because there's no evidence in identifying the correct date
SELECT
    COUNT(*) AS invalid_delivery_date_records
FROM procurement_raw
WHERE Delivery_Date < Order_Date;
-- Step 15. Check order status
SELECT
    Order_Status,
    COUNT(*) AS total_records
FROM procurement_raw
GROUP BY Order_Status
ORDER BY total_records DESC;
-- Step 16. Check supplier concistency
SELECT
    Supplier,
    COUNT(*) AS total_records
FROM procurement_raw
GROUP BY Supplier
ORDER BY total_records DESC;
-- Step 17. Check item categories
SELECT
    Item_Category,
    COUNT(*) AS total_records
FROM procurement_raw
GROUP BY Item_Category
ORDER BY total_records DESC;
-- Step 18. Check compliance values
SELECT
    Compliance,
    COUNT(*) AS total_records
FROM procurement_raw
GROUP BY Compliance
ORDER BY total_records DESC;
-- Step 19. Check zero values
SELECT *
FROM procurement_raw
WHERE
    Quantity = 0
    OR Unit_Price = 0
    OR Negotiated_Price = 0;
    
-- PHASE 5 - IDENTIFY AND ANALYZE MISSING VALUES

-- STEP 20. Check missing values across all columns
SELECT
    SUM(PO_ID IS NULL) AS missing_PO_ID,
    SUM(Supplier IS NULL) AS missing_Supplier,
    SUM(Order_Date IS NULL) AS missing_Order_Date,
    SUM(Delivery_Date IS NULL) AS missing_Delivery_Date,
    SUM(Item_Category IS NULL) AS missing_Item_Category,
    SUM(Order_Status IS NULL) AS missing_Order_Status,
    SUM(Quantity IS NULL) AS missing_Quantity,
    SUM(Unit_Price IS NULL) AS missing_Unit_Price,
    SUM(Negotiated_Price IS NULL) AS missing_Negotiated_Price,
    SUM(Defective_Units IS NULL) AS missing_Defective_Units,
    SUM(Compliance IS NULL) AS missing_Compliance
FROM procurement_raw;
# Delivery_Date: 87, Defective_Units: 136, all other columns: 0
-- Step 21. Check missing delivery dates by order status
SELECT
    Order_Status,
    COUNT(*) AS missing_delivery_records
FROM procurement_raw
WHERE Delivery_Date IS NULL
GROUP BY Order_Status
ORDER BY missing_delivery_records DESC;
# Business finding: 68 delivered purchase orders have no recorded delivery date. This deserves investigation.
-- Step 22. Check missing defective units by order status
SELECT
    Order_Status,
    COUNT(*) AS missing_defective_records
FROM procurement_raw
WHERE Defective_Units IS NULL
GROUP BY Order_Status
ORDER BY missing_defective_records DESC;
# Business finding: Most missing defect information is associated with delivered orders.
-- Step 23. Check records with both values missing
SELECT
    COUNT(*) AS records_missing_both
FROM procurement_raw
WHERE
    Delivery_Date IS NULL
    AND Defective_Units IS NULL;
    
-- PHASE 6 - ANALYZE DATE COVERAGE AND TRENDS

-- Step 24. Find the earliest and latest dates
SELECT
    MIN(Order_Date) AS earliest_order_date,
    MAX(Order_Date) AS latest_order_date,
    MIN(Delivery_Date) AS earliest_delivery_date,
    MAX(Delivery_Date) AS latest_delivery_date
FROM procurement_raw;
-- Step 25. Count purchase orders per year
SELECT
    YEAR(Order_Date) AS order_year,
    COUNT(*) AS total_purchase_orders
FROM procurement_raw
GROUP BY YEAR(Order_Date)
ORDER BY order_year;
-- Step 26. Count purchase orders per month
SELECT
    YEAR(Order_Date) AS order_year,
    MONTH(Order_Date) AS order_month,
    COUNT(*) AS total_purchase_orders
FROM procurement_raw
GROUP BY
    YEAR(Order_Date),
    MONTH(Order_Date)
ORDER BY
    order_year,
    order_month;
    
-- PHASE 7 - CHECK TEXT FORMATTING

-- Step 27. Check leading and trailing spaces
SELECT *
FROM procurement_raw
WHERE
    Supplier <> TRIM(Supplier)
    OR Item_Category <> TRIM(Item_Category)
    OR Order_Status <> TRIM(Order_Status)
    OR Compliance <> TRIM(Compliance);
-- Step 28. Check empty text values
SELECT *
FROM procurement_raw
WHERE
    TRIM(Supplier) = ''
    OR TRIM(Item_Category) = ''
    OR TRIM(Order_Status) = ''
    OR TRIM(Compliance) = '';
    
-- PHASE 8 - CREATE AND VERIFY THE CLEANED TABLE

-- Step 29. Create the cleaned table
CREATE TABLE procurement_cleaned AS
SELECT *
FROM procurement_raw;
-- Step 30. Count the cleaned records
SELECT COUNT(*) AS total_records
FROM procurement_cleaned;
-- Step 31. Compare the raw and the cleaned tables
SELECT
    (SELECT COUNT(*) FROM procurement_raw) AS raw_records,
    (SELECT COUNT(*) FROM procurement_cleaned) AS cleaned_records;
-- Step 32. Perform final validation
SELECT
    COUNT(*) AS total_records,
    SUM(Delivery_Date IS NULL) AS missing_delivery_dates,
    SUM(Defective_Units IS NULL) AS missing_defective_units,
    SUM(Delivery_Date < Order_Date) AS invalid_delivery_dates
FROM procurement_cleaned;