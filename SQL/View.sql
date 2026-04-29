CREATE VIEW customer_country_view AS
WITH ranked_country AS (
    SELECT 
        customerid,
        country,
        SUM(revenue) AS total_revenue,
        ROW_NUMBER() OVER (
            PARTITION BY customerid 
            ORDER BY SUM(revenue) DESC
        ) AS rn
    FROM clean_transactions
    GROUP BY customerid, country
)
SELECT 
    r.customerid,
    r.customer_segment,
    rc.country
FROM rfm_final r
JOIN ranked_country rc
    ON r.customerid = rc.customerid
WHERE rc.rn = 1;

SELECT * FROM customer_country_view;