WITH rfm_base AS (
SELECT customerid,
EXTRACT(DAY FROM (SELECT MAX(invoicedate) FROM clean_transactions) - MAX(invoicedate)) AS recency,
COUNT(DISTINCT invoiceno) AS frequency,
SUM(revenue) AS monetary
FROM clean_transactions
GROUP BY customerid
)
SELECT 
MIN(recency) AS min_recency,
MAX(recency) AS max_recency,
ROUND(AVG(recency)::numeric, 2) AS avg_recency,
PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY recency) AS median_recency,
MIN(frequency) AS min_frequency,
MAX(frequency) AS max_frequency,
ROUND(AVG(frequency)::numeric, 2) AS avg_frequency,
PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY frequency) AS median_frequency,
MIN(monetary) AS min_monetary,
MAX(monetary) AS max_monetary,
ROUND(AVG(monetary)::numeric, 2) AS avg_monetary,
PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY monetary) AS median_monetary
FROM rfm_base;