1. /* — What percentage of revenue comes from each segment? */
SELECT 
    customer_segment,
    SUM(monetary) AS segment_revenue,
    ROUND(((SUM(monetary) / (SELECT SUM(monetary) FROM rfm_final)) * 100)::numeric, 2) AS revenue_percentage
    FROM rfm_final
    GROUP BY customer_segment
   ORDER BY revenue_percentage DESC;

2. /* How many customers are At Risk and what is the revenue at stake? */
SELECT customer_segment,
COUNT(customerid) AS at_risk_customers,
SUM(monetary) AS revenue_at_stake
FROM rfm_final
WHERE customer_segment = 'At Risk'
GROUP BY customer_segment;

3. /*Which country has the highest average customer value? */
SELECT country, AVG(revenue) AS avg_customer_value
FROM clean_transactions
GROUP BY country
ORDER BY avg_customer_value DESC
LIMIT 1;


4. /*What is the average order frequency and monetary value for each segment? */
SELECT customer_segment, avg(frequency) AS avg_frequency, avg(monetary) AS avg_monetary
FROM rfm_final
GROUP BY customer_segment
ORDER BY customer_segment;

5. /* What products do Champions buy most? */
SELECT ct.description , COUNT(*) AS purchase_count
FROM clean_transactions ct JOIN
rfm_final rfm ON
ct.customerid = rfm.customerid
WHERE rfm.customer_segment = 'Champions'
GROUP BY ct.description
ORDER BY purchase_count DESC
LIMIT 10;

6. /* Which segment has the highest average order value?
Business reason: Helps identify which customers spend the most per single order — not just in total.  */
SELECT customer_segment,
ROUND(AVG(monetary)::numeric, 2) AS avg_order_value
FROM rfm_final
GROUP BY customer_segment
ORDER BY avg_order_value DESC;

7./*— How many customers made only one purchase?
Business reason: One time buyers are a huge missed opportunity. 
If you can convert them to repeat buyers, revenue grows significantly.*/
SELECT COUNT(customerid) AS one_time_buyers
FROM rfm_final
WHERE frequency = 1;
--This shows which segments these one time buyers fall into — then we can suggest specific actions for each segment--
SELECT customer_segment, COUNT(customerid) AS one_time_buyers
FROM rfm_final
WHERE frequency = 1
GROUP BY customer_segment
ORDER BY one_time_buyers DESC;

8. /* Which country has the most At Risk customers?
Business reason: Helps marketing team focus win-back campaigns geographically. */
SELECT ct.country , COUNT(DISTINCT rfm.customerid) AS total_count
FROM clean_transactions ct JOIN
rfm_final rfm ON
ct.customerid = rfm.customerid
WHERE rfm.customer_segment = 'At Risk'
GROUP BY ct.country
ORDER BY total_count DESC;

9. /*What is the revenue contribution of top 10% customers?
Business reason: Classic business insight — often 10% of customers drive 60-70% of revenue. Proves where to focus.*/
WITH top_customers AS (
    SELECT customerid, monetary
    FROM rfm_final
    ORDER BY monetary DESC
    LIMIT (SELECT ROUND(COUNT(*) * 0.1) FROM rfm_final)
)
SELECT 
    COUNT(customerid) AS customer_count,
    ROUND(SUM(monetary)::numeric, 2) AS revenue,
    ROUND((SUM(monetary) / (SELECT SUM(monetary) FROM rfm_final) * 100)::numeric, 2) AS revenue_percentage
FROM top_customers;

-- Customer segmentation breakdown for above
WITH top_customers AS (
SELECT customerid, monetary
FROM rfm_final
ORDER BY monetary DESC
LIMIT (SELECT ROUND(COUNT(*) * 0.1) FROM rfm_final)
)
SELECT rfm.customer_segment, COUNT(*) AS count
FROM top_customers tc
JOIN rfm_final rfm ON tc.customerid = rfm.customerid
GROUP BY rfm.customer_segment
ORDER BY count DESC;

10. /* — Month with highest revenue?
Business reason: Identifies seasonal peaks — helps with inventory planning and campaign timing. */
SELECT 
EXTRACT(MONTH FROM invoicedate) AS month,
EXTRACT(YEAR FROM invoicedate) AS year,
ROUND(SUM(revenue)::numeric, 2) AS total_revenue
FROM clean_transactions
GROUP BY year, month
ORDER BY total_revenue DESC;
