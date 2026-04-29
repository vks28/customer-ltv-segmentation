WITH rfm_base AS (
SELECT customerid,
EXTRACT(DAY FROM (SELECT MAX(invoicedate) FROM clean_transactions) - MAX(invoicedate)) AS recency,
COUNT(DISTINCT invoiceno) AS frequency,
SUM(revenue) AS monetary
FROM clean_transactions
GROUP BY customerid
)
SELECT 
CASE
    WHEN frequency = 1 THEN '1'
    WHEN frequency BETWEEN 2 AND 3 THEN '2-3'
    WHEN frequency BETWEEN 4 AND 6 THEN '4-6'
    WHEN frequency BETWEEN 7 AND 12 THEN '7-12'
    WHEN frequency BETWEEN 13 AND 20 THEN '13-20'
    ELSE '21+'
END AS frequency_group,
COUNT(customerid) AS customer_count
FROM rfm_base
GROUP BY frequency_group
ORDER BY MIN(frequency);


WITH rfm_base AS (
SELECT customerid,
EXTRACT(DAY FROM (SELECT MAX(invoicedate) FROM clean_transactions) - MAX(invoicedate)) AS recency,
COUNT(DISTINCT invoiceno) AS frequency,
SUM(revenue) AS monetary
FROM clean_transactions
GROUP BY customerid
)
SELECT 
CASE
    WHEN monetary < 674 THEN 'Below 674'
    WHEN monetary BETWEEN 674 AND 999 THEN '674-999'
    WHEN monetary BETWEEN 1000 AND 2999 THEN '1000-2999'
    WHEN monetary BETWEEN 3000 AND 9999 THEN '3000-9999'
    ELSE '10000+'
END AS monetary_group,
COUNT(customerid) AS customer_count
FROM rfm_base
GROUP BY monetary_group
ORDER BY MIN(monetary);