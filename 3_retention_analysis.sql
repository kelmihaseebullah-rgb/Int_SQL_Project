WITH customer_lastpurchase AS (
	SELECT 
		customerkey,
		cleaned_name,
		orderdate,
		ROW_NUMBER() OVER(PARTITION BY customerkey ORDER BY orderdate DESC ) AS rn,
		first_purchase_date,
		cohort_year 
	FROM 
		cohort_analysis
), churned_customers AS (
	SELECT 
		customerkey,
		cleaned_name,
		orderdate AS last_purchase,
		CASE 
			WHEN orderdate < (SELECT MAX(orderdate) FROM sales) - interval '6 months' THEN 'CHURNED'
			ELSE 'Active'
		END AS customerstatus,
		cohort_year
		
	FROM customer_lastpurchase 
	WHERE rn =1
		AND first_purchase_date < (SELECT MAX(orderdate) FROM sales) - interval '6 months'
)
SELECT
	cohort_year,
	customerstatus,
	COUNT(customerkey) AS num_customers,
	SUM(COUNT(customerkey)) OVER(PARTITION BY cohort_year ) AS total_customers,
	ROUND(COUNT(customerkey) / SUM(COUNT(customerkey)) OVER(PARTITION BY cohort_year), 2) AS status_percentage
FROM churned_customers 
GROUP BY cohort_year, 
		customerstatus
		 
