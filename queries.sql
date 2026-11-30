-- Dunnhumby "The Complete Journey": 13 analysis queries (PostgreSQL)
-- Run schema.sql first to create and load the tables.

-- QUE 1
-- Find the number of orders that are small, medium or large order value (small: 0-5$, medium: 5-10$, large: 10+)
with cte AS(
	SELECT 
		sales_value,
		case when sales_value >= 0 and sales_value < 5 then 'small' when sales_value >= 5 and sales_value < 10 then 'medium' else 'large' end AS sizes 
	FROM 
		transaction_data
)
SELECT
	sizes,
	count(sizes) AS count_of_sizes 
FROM 
	cte 
GROUP BY 
	sizes;

-- QUE 2
-- Find top 3 stores with highest foot traffic (foot traffic: number of customers transacting)
SELECT
	store_id,
	count(distinct household_key) AS foot_traffic 
FROM 
	transaction_data 
GROUP BY 
	store_id 
ORDER BY 
	foot_traffic desc limit 3;

-- QUE 3
-- Basic customer profiling: first and last visit, number of visits, average money spent per visit and total money spent
SELECT
	household_key,
	min(day) AS first_visit_day,
	max(day) AS last_visit_day,
	count(household_key) AS number_of_visits,
	round(avg(sales_value)::numeric,2) AS avg_spent_per_visit,
	round(sum(sales_value)::numeric,2) AS total_money_spent 
FROM
	transaction_data 
GROUP BY
	household_key 
ORDER BY 
	household_key;

-- QUE 4
-- Single-customer analysis of the highest-spending customer who has demographic information
-- (not all customers in transaction_data are present in hh_demographic): demographics plus profiling data
with cte AS(
	SELECT 
		t.household_key,
		sum(sales_value) 
	FROM 
		transaction_data t join hh_demographic h on t.household_key=h.household_key 
	GROUP BY
		t.household_key 
	ORDER BY 
		2 desc limit 1 
),cte2 AS(
	SELECT 
		age_desc,
		martial_status_code,
		income_desc,
		homeowner_desc,
		hh_comp_desc,
		household_size_desc,
		household_key 
	FROM 
		hh_demographic 
	WHERE
		household_key = (SELECT household_key FROM cte)
),cte3 AS(
	SELECT 
		c2.*,
		min(day) AS first_visit,
		max(day) AS last_visit,
	 	count(*) AS number_of_visits,
		avg(sales_value) AS avg_sales_per_visit,
		sum(sales_value),
		max(sales_value),
		min(sales_value),
		product_id,
		store_id 
	FROM 
		transaction_data t join cte2 c2 on t.household_key = c2.household_key  
	WHERE 
		t.household_key = (SELECT household_key FROM cte)  
	GROUP BY 
		c2.age_desc,c2.martial_status_code,c2.income_desc,c2.homeowner_desc,c2.hh_comp_desc,c2.household_size_desc,t.product_id,t.store_id,c2.household_key
),cte4 AS(
	SELECT 
		product_id,
		count(product_id) 
	FROM 
		transaction_data 
	WHERE	
		household_key = (SELECT household_key FROM cte) 
	GROUP BY
		product_id
	ORDER BY
		2 desc limit 1
),cte5 AS(
	SELECT 
		c3.*,
		p.commodity_desc,
		p.sub_commodity_desc
	FROM 
		product p join cte3 c3 on c3.product_id = p.product_id 
	WHERE 
		c3.product_id = (SELECT product_id FROM cte4)
),cte6 AS (
	SELECT
		store_id,
		count(store_id),
		sum(sales_value) total_spent
	FROM
		transaction_data
	WHERE
		household_key = (SELECT household_key FROM cte) 
	GROUP BY 
		store_id 	
	ORDER BY 
		2 desc limit 1
),cte7 AS (
	SELECT
		c5.*,
		c6.total_spent
	FROM 
		cte5 c5 join cte6 c6 on c5.store_id = c6.store_id
),cte8 AS(
	SELECT
		household_key,
		min(quantity) AS min_quantity,
		max(quantity) AS max_quantity,
		avg(quantity) AS avg_quantity 
	FROM 
		transaction_data t 
	WHERE 
		household_key = (SELECT household_key FROM cte) 
	GROUP BY
		household_key
),cte9 AS(
	SELECT
		c7.*,
		c8.min_quantity,
		c8.max_quantity,
		c8.avg_quantity 
	FROM 
		cte8 c8 join cte7 c7 using (household_key)
),cte10 AS(
	SELECT
		household_key,
		count(*) coupon_count 
	FROM 
		coupon_redempt 
	WHERE
		household_key = (select household_key from cte) 
	GROUP BY
		 household_key
),cte11 AS(
	SELECT
		c9.*,
		c10.coupon_count 
	FROM 
		cte9 c9 join cte10 c10 using(household_key)
)
SELECT 
	c11.*,
	c.description,
	c.campaign 
FROM
	campaign_table c join cte11 c11 using(household_key);

-- QUE 5
-- Find products which are most frequently bought together
with cte as(
	SELECT 
		t1.basket_id AS bid,
		t1.product_id AS product_1,
		t2.product_id AS product_2 
	FROM
		transaction_data t1 join transaction_data t2 on t1.basket_id = t2.basket_id and t1.product_id < t2.product_id
)
SELECT 
	product_1,
	product_2,
	count(*) AS frequency 
FROM 
	cte 
GROUP BY
	product_1,product_2 having count(*)>1 
ORDER BY
	count(*) desc;

-- QUE 6
-- Find the weeks each household shops in and their cumulative spending over time (sum over partition)
SELECT 
	household_key,
	week_no,
	SUM(sales_value)::numeric AS total_sales_per_week,
	SUM(SUM(sales_value::numeric)) OVER (PARTITION BY household_key ORDER BY week_no) AS cumulative_sales 
FROM
	transaction_data 
GROUP BY
	household_key, week_no 
ORDER BY
	household_key, week_no;

-- QUE 7
-- Weekly change in Revenue Per Account (RPA): each customer's spending compared to last week (LAG)
with cte as(
	SELECT 
		household_key,
		week_no,
		SUM(sales_value)::numeric AS sales 
	FROM 
		transaction_data 
	GROUP BY
		household_key, week_no 
	ORDER BY
		household_key, week_no
)
SELECT
	household_key,
	week_no,
	sales AS total_sales_per_week,
	sales-lag(sales) over(partition by household_key order by week_no) AS RPA 
FROM cte;

-- QUE 8
-- Number and percentage of returning customers for every week
WITH cte AS(
	SELECT
		household_key,
		week_no,
		case when lag(household_key) over(partition by household_key order by week_no)=household_key then 1 else 0 end AS returning_cust 
	FROM
		transaction_data
	GROUP BY
		week_no,household_key 
	ORDER BY
		household_key
),cte2 AS (
	SELECT
		household_key,
		week_no,
		sum(returning_cust) over(partition by week_no order by week_no) AS count_cust
	FROM
		cte
)
SELECT 
	week_no,
	count_cust AS returning_customer,
	count(household_key) AS total_customers,
	count_cust*100/count(household_key) AS percentage 
FROM
	cte2 
GROUP BY
	week_no,count_cust 
ORDER BY
	week_no;

-- QUE 9
-- Quarterly analysis: total sales per quarter (13 weeks = 1 quarter)
with cte AS (
	SELECT 
		household_key,
		sales_value,
		week_no,
		case when week_no%13=0 then week_no/13 else ceil(week_no/13)+1 end AS subquaters 
	FROM
		transaction_data 
	ORDER BY
		week_no
),
cte2 AS(
	SELECT
		household_key,
		sales_value,
		week_no,
		case when subquaters::int%4=0 then 4 else subquaters::int%4 end AS quaters 
	FROM cte
)
SELECT 
	quaters,
	round(sum(sales_value)) 
FROM 
	cte2 
GROUP BY 
	quaters 
ORDER BY 
	quaters;

-- QUE 10
-- How sales for individual stores change over the quarters
with cte AS (
	SELECT 
		store_id,
		household_key,
		sales_value,
		week_no,
		case when week_no%13=0 then week_no/13 else ceil(week_no/13)+1 end AS subquaters 
	FROM 
		transaction_data 
	ORDER BY 
		week_no
),
cte2 AS(
	SELECT 
		store_id,
		household_key,
		sales_value,
		week_no,
		case when subquaters::int%4=0 then 4 else subquaters::int%4 end AS quaters 
	FROM
		cte
)
SELECT 
	store_id,
	quaters,
	sum(sales_value) 
FROM
	cte2 
GROUP BY 
	store_id,quaters 
ORDER BY
	store_id,quaters;

-- QUE 11
-- Customer churn per quarter and year (churned customers never shop after that quarter)
with cte AS (
	SELECT 
		store_id,
		household_key,
		sales_value,
		week_no,
		case when week_no%13=0 then week_no/13 else (week_no/13)+1 end AS subquaters
	FROM 
		transaction_data
	ORDER BY 
		week_no
),
cte2 AS(
	SELECT 
		store_id,
		household_key,
		sales_value,
		week_no,
		case when subquaters::int%4=0 then 4 else subquaters::int%4 end AS quaters,ceil(subquaters/4::numeric) AS years 
	FROM
		cte 
),
cte3 AS(
	SELECT
		household_key,
		quaters,
		years,
		lead(quaters) over(partition by household_key order by household_key,quaters) AS last_quater 
	FROM 
		cte2 
	GROUP BY
		household_key,quaters,years
)
SELECT
	household_key,
	years,
	quaters 
FROM 
	cte3 
WHERE 
	last_quater isnull and quaters<>4 
ORDER BY	
	years,quaters;

-- QUE 12
-- Retained customers per quarter (households present in a previous quarter and in the current quarter)
with cte as (
	SELECT 
		household_key,
		week_no,
		case when week_no%13=0 then week_no/13 else (week_no/13)+1 end AS subquarters
	FROM 
		transaction_data 
	ORDER BY 
		WEEK_NO
),
cte2 AS(
	SELECT
		household_key,
		case when subquarters::int%4=0 then 4 else subquarters::int%4 end AS quarter,
		ceil(subquarters/4::numeric) AS years 
	FROM 
		cte 
),cte3 AS(
	SELECT
		years,
		quarter,
		household_key,
		lag(household_key) over(partition by household_key order by years,quarter) AS retained_customers 
	FROM 
		cte2 
	GROUP BY 
		quarter,years,household_key 
	ORDER BY 
		years,quarter,3
)
SELECT 
	years,
	quarter,
	retained_customers 
FROM
	cte3 
WHERE 
	retained_customers is not null;

-- QUE 13
-- Customer lifetime value (CLV) for each age group
with household_key_sum AS(
	SELECT
		household_key 
	FROM 
		transaction_data 
	GROUP BY 
		household_key
),avg_purchase_frequency as(
	SELECT
		count(*)/(select count(*) from household_key_sum) AS avg_purchase_frequency 
	FROM 
		transaction_data	
),avg_purchase_value AS(
	SELECT
		avg(sales_value) AS avg_purchase_value 
	FROM transaction_data
),life_span_clv AS(
	SELECT
		household_key,
		sum(sales_value) AS total_spent,
		count(*) AS purchase_count,
		min(day) AS first_visit,
		max(day) AS last_visit,
		max(day)-min(day) AS lifespan,
		((select avg_purchase_value from avg_purchase_value)*(select avg_purchase_frequency from avg_purchase_frequency))/711 AS daily_cust_value 
	FROM 
		transaction_data 
	GROUP BY 
		household_key
)
SELECT 
	age_desc,
	round(avg(lifespan*daily_cust_value)::numeric,2) AS avg_clv
FROM 
	life_span_clv join hh_demographic using(household_key) 
GROUP BY 
	age_desc;
