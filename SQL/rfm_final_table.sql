CREATE TABLE rfm_final AS
WITH rfm_base AS (
SELECT customerid,
EXTRACT(DAY FROM (SELECT MAX(invoicedate) FROM clean_transactions) - MAX(invoicedate)) AS recency,
COUNT(DISTINCT invoiceno) AS frequency,
SUM(revenue) AS monetary
FROM clean_transactions
GROUP BY customerid
),
rfm_scores AS(
SELECT customerid,
recency, frequency, monetary,
NTILE(5) OVER (ORDER BY recency DESC) AS r_score,
CASE
    WHEN frequency >= 13 THEN 5
    WHEN frequency >= 7 THEN 4
    WHEN frequency >= 4 THEN 3
    WHEN frequency >= 2 THEN 2
    ELSE 1
END AS f_score,
CASE
    WHEN monetary >= 10000 THEN 5
    WHEN monetary >= 3000 THEN 4
    WHEN monetary >= 1000 THEN 3
    WHEN monetary >= 674 THEN 2
    ELSE 1
END AS m_score
FROM rfm_base
),
rfm_segments AS(
SELECT *,
CASE 
WHEN r_score = 5 AND f_score = 5 THEN 'Champions'
WHEN r_score IN (4,5) AND f_score = 3 THEN 'Potential Loyalists'
WHEN r_score >=3 AND  f_score >=4  THEN 'Loyal Customers'
WHEN r_score >=4 AND f_score <=2 THEN 'Promising Customers'
WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk'
WHEN r_score IN (2,3) AND f_score IN (1,2,3) THEN 'Need Attention'
WHEN r_score =1  AND f_score <=2 THEN 'Lost'
ELSE 'Uncategorized'
END AS customer_segment
FROM rfm_scores
)
SELECT * FROM rfm_segments; 

/*Counting every segment count*/
SELECT customer_segment, COUNT(customerid) AS total
FROM rfm_final
GROUP BY customer_segment
ORDER BY total DESC;



