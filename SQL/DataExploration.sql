-- Table Creation --
CREATE TABLE transactions (
    InvoiceNo VARCHAR(20),
    StockCode VARCHAR(20),
    Description VARCHAR(255),
    Quantity INT,
    InvoiceDate TIMESTAMP,
    UnitPrice FLOAT,
    CustomerID FLOAT,
    Country VARCHAR(100)
);

-- Checking Total Rowcounts --
SELECT COUNT(*) FROM transactions;

-- PreViewing Data --
SELECT * FROM transactions LIMIT 20;

-- Data Profling --
1. -- Check For NUll Values in Customer ID --
SELECT COUNT(*) FROM transactions WHERE customerid IS NULL; --135080--
2. -- Check For Negative Quantities in Quantity column --
SELECT COUNT(*) FROM transactions WHERE quantity < 0; -- 10624 --
3. -- Check For Zero / Negative Prices --
SELECT count(*) FROM transactions WHERE unitprice <= 0; --2517--
4. -- Check For Cancellations --
SELECT count(*) FROM transactions WHERE invoiceno LIKE 'C%'; --9288--
5. -- NULL check for all remaining columns at once
SELECT 
  COUNT(*) - COUNT(stockcode) AS null_stockcode, --0--
  COUNT(*) - COUNT(description) AS null_description, --1454--
  COUNT(*) - COUNT(invoicedate) AS null_invoicedate, --0--
  COUNT(*) - COUNT(country) AS null_country --0--
FROM transactions;


-- Creating new table "cleaned_transactions" for analysis , leaving the original data untouched --
CREATE TABLE clean_transactions AS 
SELECT invoiceno,
       stockcode,
	   description,
	   quantity ,
	   invoicedate,
	   unitprice ,
	   quantity * unitprice AS revenue,
	   customerid ,
	   country
	   FROM transactions
	   WHERE customerid IS NOT NULL
	    AND quantity > 0
	  AND  unitprice > 0
;

-- Total Rows after cleaning the data ---
SELECT COUNT(*) FROM clean_transactions;

SELECT * FROM clean_transactions LIMIT 20;

-- Calculating RFM Metrics per customer --
WITH rfm_base AS (
SELECT customerid,
EXTRACT(DAY FROM (SELECT MAX(invoicedate) FROM clean_transactions) - MAX(invoicedate))
AS recency,
COUNT(DISTINCT(invoiceno)) AS frequency,
SUM(revenue) AS monetary
FROM clean_transactions
GROUP BY customerid)
SELECT * FROM rfm_base;
-- Total Unique Customers in Data --
SELECT COUNT(DISTINCT customerid) FROM clean_transactions;

