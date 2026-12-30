# Procurement Data Cleaning & Quality Validation Using MySQL

## Project Overview

This project focuses on cleaning, organizing, and checking a procurement dataset using MySQL.

The dataset contains 777 purchase order records with information about suppliers, order dates, delivery dates, item categories, prices, quantities, defective units, and order status.

The goal of this project was to prepare the data for future analysis by identifying missing information, checking incorrect values, and making sure the records were properly organized.

## Tools Used

- MySQL
- MySQL Workbench

## Dataset Information

The dataset contains 777 records and 11 columns.

Some of the information included:
- Purchase Order ID
- Supplier
- Order Date
- Delivery Date
- Item Category
- Order Status
- Quantity
- Unit Price
- Negotiated Price
- Defective Units
- Compliance

## Project Process

### 1. Data Import

- Created a database named `procurement_analysis`.
- Imported the original CSV file into a staging table.
- Used a separate table to prepare the data before transferring it into the main table.

### 2. Data Type Conversion

Converted the columns into appropriate data types:

- Dates were converted into DATE.
- Quantities and defective units were converted into whole numbers.
- Prices were converted into DECIMAL.
- Empty cells were converted into SQL NULL values.

### 3. Data Quality Checks

Performed several checks to identify possible data problems:

- Checked for duplicate purchase order IDs.
- Checked for missing values.
- Checked for negative quantities and prices.
- Checked whether negotiated prices were higher than unit prices.
- Checked whether defective units exceeded the ordered quantity.
- Checked for delivery dates earlier than order dates.
- Checked for unnecessary spaces and empty text values.

### 4. Findings

The following data-quality issues were identified:

| Issue | Records Found |
|---|---:|
| Missing Delivery Dates | 87 |
| Missing Defective-Unit Values | 136 |
| Invalid Delivery Dates | 1 |
| Duplicate Purchase Order IDs | 0 |
| Negative Numerical Values | 0 |

Additional findings:
- 68 orders marked as Delivered had missing delivery dates.
- 15 records had both missing delivery dates and missing defective-unit values.
- No records had negotiated prices higher than unit prices.
- No records had defective units greater than the ordered quantity.

### 5. Data Verification

- Created a separate table for the checked data.
- Verified that all 777 records were properly transferred.
- Compared the original and new table record counts.
- Preserved missing and questionable values instead of guessing or changing information without supporting evidence.

## SQL Functions and Commands Used

| SQL Function / Command | Purpose |
|---|---|
| `CREATE DATABASE` | Creates a database. |
| `CREATE TABLE` | Creates a table. |
| `INSERT INTO` | Transfers data into another table. |
| `SELECT` | Retrieves data. |
| `WHERE` | Filters records based on conditions. |
| `GROUP BY` | Groups records for counting and analysis. |
| `ORDER BY` | Sorts query results. |
| `COUNT()` | Counts records. |
| `SUM()` | Calculates totals. |
| `MIN()` and `MAX()` | Finds the lowest and highest values. |
| `TRIM()` | Removes unnecessary spaces. |
| `NULLIF()` | Converts empty values into NULL. |
| `CAST()` | Converts data into another data type. |
| `STR_TO_DATE()` | Converts text into date values. |
| `REGEXP` | Checks text using a pattern. |
| `CASE` | Applies conditions to return different results. |

## Project Outcome

Through this project, I practiced using MySQL to import, organize, and check procurement data.

I learned how to handle missing values, convert data types, identify possible errors, and verify records.

The findings can help prepare the dataset for future procurement analysis, such as supplier performance, delivery performance, and product quality reporting.

## Skills Demonstrated

- SQL Data Cleaning
- Data Validation
- Missing Value Analysis
- Duplicate Checking
- Data Type Conversion
- Data Quality Assessment
- Basic Procurement Data Analysis
