CREATE DATABASE Olist_Ecommerce_DB;

USE Olist_Ecommerce_DB;

-- Create Fact Table From Raw_Data (What Happened, WHEN, HOW MUCH)

SELECT 
	oi.order_id,
	CAST(o.order_purchase_timestamp AS DATE) AS ORDER_DATE,
	DATEDIFF(DAY,o.order_purchase_timestamp,
			 o.order_delivered_customer_date) as DELIVERY_DAYS,
	SUM(oi.price) AS ORDER_PRODUCT_VALUES,
	SUM(oi.freight_value) AS TOTAL_FREIGHT_VALUE
INTO dbo.fact_orders
FROM dbo.raw_order_items oi
JOIN dbo.raw_orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY oi.order_id
		,CAST(o.order_purchase_timestamp AS DATE),
		DATEDIFF(DAY,o.order_purchase_timestamp,
			 o.order_delivered_customer_date);

SELECT TOP 5 * 
FROM dbo.fact_orders;

-- Create a view to enrich fact_orders with customer information
-- We use a VIEW so the fact table remains clean and unchanged

CREATE VIEW dbo.vw_fact_orders_customer AS
SELECT 
		f.order_id,
		f.ORDER_DATE,
		f.DELIVERY_DAYS,
		f.ORDER_PRODUCT_VALUES,
		f.TOTAL_FREIGHT_VALUE,
		c.customer_city,
		c.customer_state
FROM dbo.fact_orders f 
JOIN dbo.raw_orders o ON f.order_id = o.order_id
	JOIN dbo.raw_customers c ON o.customer_id = c.customer_id;


SELECT * 
FROM dbo.vw_fact_orders_customer;


-- DESCRIPTIVE ANALYSIS — WHAT happened?

-- Total number of delivered orders
SELECT COUNT(*) AS TOTAL_ORDERS 
FROM dbo.fact_orders -- 96478

-- Total product revenue
SELECT 
    SUM(order_product_values) AS total_product_revenue
FROM dbo.fact_orders; -- 13221498.1120569

-- Total freight cost
SELECT 
    SUM(total_freight_value) AS total_freight_cost
FROM dbo.fact_orders; --2198275.64293441

-- Average delivery days
SELECT 
    AVG(delivery_days) AS avg_delivery_days
FROM dbo.fact_orders; -- 12 Days



-- WHERE Analysis

-- Number of orders by state
SELECT 
	customer_state,
	COUNT(*) AS total_orders
FROM dbo.vw_fact_orders_customer
GROUP BY customer_state
ORDER BY total_orders DESC; -- SP,RJ,MG


-- Product revenue by state
SELECT 
	customer_state,
	SUM(ORDER_PRODUCT_VALUES) AS total_revenue
FROM dbo.vw_fact_orders_customer
GROUP BY customer_state
ORDER BY total_revenue DESC; -- SP,RJ,MG

-- Average delivery days by state
SELECT 
	customer_state,
	AVG(DELIVERY_DAYS) AS avg_delivery_days
FROM dbo.vw_fact_orders_customer
GROUP BY customer_state
ORDER BY avg_delivery_days DESC;

--Compare Revenue vs Delivery Days

SELECT 
	customer_state,
	COUNT(*) AS total_orders,
	SUM(ORDER_PRODUCT_VALUES) AS total_revenue,
	AVG(DELIVERY_DAYS) AS avg_delivery_days
FROM dbo.vw_fact_orders_customer
GROUP BY customer_state
ORDER BY avg_delivery_days DESC;

-- "High delivery time is a key reason for low orders and low revenue in rural states."
-- "High delivery days → low demand & revenue in RR, AP, AM"



-- WHAT NEXT?

--If delivery days remain high in RR, AP, AM, what will happen?

-- "Orders will stay low"
-- "Revenue will stay low"
-- "These states will not grow"


-- WHAT TO DO?

-- "Improve logistics partners in rural states"
-- "Add local warehouses"
-- "Optimize delivery routes"
-- "Set correct delivery expectations"


-- FINAL CASE STUDY SUMMARY
/*
Orders and revenue are highest in SP, RJ, and MG.
Rural states like RR, AP, and AM have significantly lower orders and revenue.
These states also show much higher average delivery days (26–29 days).
This indicates that delivery delay is a key reason for poor performance.
If delivery speed is not improved, demand will remain low.
Improving logistics in these states can increase orders and revenue.
*/


--Hypothesis Testing Using SQL

--Get Average Delivery Days & Orders

SELECT
    customer_state,
    COUNT(*) AS total_orders,
    AVG(delivery_days) AS avg_delivery_days
FROM dbo.vw_fact_orders_customer
GROUP BY customer_state;

-- Conclusion

/*
High delivery days → consistently low orders

Pattern repeats across states

We REJECT Null Hypothesis (H₀)
We ACCEPT Alternative Hypothesis (H₁)
*/


/*Null hypothesis that delivery time does not affect orders is rejected.
Data shows that states with higher delivery days have significantly lower order volumes.
Therefore, delivery time has a negative impact on demand.*/


--business questions:

--Monthly revenue trend

--Order growth over time

--Is delivery improving or worsening?

/*
Monthly Revenue Trend
This query shows how product revenue changes month by month.
Used for trend analysis (WHAT NEXT).
*/

SELECT 
	FORMAT(order_date,'yyyy-MM') AS order_month,
	SUM(ORDER_PRODUCT_VALUES) AS monthly_revenue
FROM dbo.fact_orders
GROUP BY FORMAT(order_date,'yyyy-MM')
ORDER BY order_month;


/*
Monthly Order Growth
This query shows how order volume changes over time.
*/

SELECT
    FORMAT(order_date, 'yyyy-MM') AS order_month,
    COUNT(*) AS total_orders
FROM dbo.fact_orders
GROUP BY FORMAT(order_date, 'yyyy-MM')
ORDER BY order_month;


/*
Delivery Performance Trend
This query tracks average delivery days over time.
*/

SELECT
    FORMAT(order_date, 'yyyy-MM') AS order_month,
    AVG(delivery_days) AS avg_delivery_days
FROM dbo.fact_orders
GROUP BY FORMAT(order_date, 'yyyy-MM')
ORDER BY order_month;

