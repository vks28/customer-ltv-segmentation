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
)
SELECT * FROM rfm_scores;
--ORDER BY r_score DESC, f_score DESC, m_score DESC;
/*SELECT r_score, f_score, m_score, COUNT(*) 
FROM rfm_scores
GROUP BY r_score, f_score, m_score
ORDER BY r_score DESC, f_score DESC, m_score DESC;*/
