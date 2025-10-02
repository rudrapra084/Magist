use magist123;

-- What categories of tech products does Magist have? (creating an extra table would be a good idea!)
create table IF not exists tech_categories(
select 
	*
from
	product_category_name_translation
where product_category_name_english in ("audio", "computers", "computers_accessories", "electronics", "pc_gamer", "tablets_printing_image")
);

select *
from tech_categories;


-- How many products of these tech categories have been sold (within the time window of the database snapshot)?     

select
	*
from
	order_items;

select
	*
from
	products;
    
SELECT COUNT(DISTINCT(oi.product_id)) AS tech_products_sold
FROM order_items oi
LEFT JOIN products p ON oi.product_id = p.product_id
WHERE p.product_category_name IN (SELECT product_category_name FROM tech_categories); 

-- tech_products_sold = 2256 as each distinct tech product

-- What percentage does that represent from the overall number of products sold?
-- First I find all the counts in order

SELECT COUNT(*) AS total_products_sold
FROM order_items;

-- Total products sold = 112650

SELECT COUNT(*) AS tech_products_sold
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
WHERE p.product_category_name IN (
    SELECT product_category_name FROM tech_categories
);

-- Tech products sold = 11253

SELECT
    tech.tech_products_sold,
    total.total_products_sold,
    ROUND(100.0 * tech.tech_products_sold / total.total_products_sold) AS tech_sales_percentage
FROM
    (
        SELECT COUNT(*) AS tech_products_sold
        FROM order_items oi
        JOIN products p ON oi.product_id = p.product_id
        WHERE p.product_category_name IN 
            (SELECT product_category_name FROM tech_categories)
	) AS tech,
    (
        SELECT COUNT(*) AS total_products_sold
        FROM order_items
    ) AS total;

-- Tech products sold which is 11253 / Total products sold which is 112650 = Tech sales percentage is 10%
    
  -- What’s the average price of the products being sold?
  
  select 
	avg(price)
  from order_items;

-- Average price is 120.65

-- Are expensive tech products popular?   No
SELECT
	products.product_category_name,
    COUNT(order_items.product_id) AS sold_exp_tech_products,
    CASE
		WHEN COUNT(order_items.product_id) >= 1000	 	THEN 	"high sales"
		WHEN COUNT(order_items.product_id) < 100		THEN 	"low sales"
        ELSE 													"medium sales"
	END AS sales_rating
FROM order_items
	JOIN products
    ON products.product_id = order_items.product_id
WHERE products.product_category_name IN ("audio", "electronicos", "informatica_acessorios", "pc_gamer", "pcs", "tablets_impressao_imagem")
GROUP BY products.product_category_name;

select avg(price), count(order_item_id) as num_orders, pc.product_category_name,
	case
		when price > 1000 then 'expensive'
        when price < 100 then 'cheap'
        else 'affordable'
	end as price_cat
from order_items oi
inner join products p on p.product_id = oi.product_id
inner join product_category_name_translation pc on pc.product_category_name = p.product_category_name
WHERE pc.product_category_name_english IN ("audio", "computers", "computers_accessories", "electronics", "pc_gamer", "tablets_printing_image")
group by price_cat, p.product_category_name
order by p.product_category_name, num_orders desc; 

-- So 160 tech products are expensive out of 11253

-- 2.2. In relation to the sellers:

-- How many months of data are included in the magist database?

select
*
from orders;

SELECT TIMESTAMPDIFF(month, MIN(order_purchase_timestamp), MAX(order_delivered_customer_date)) AS months_in_DB
FROM orders;

-- 25 months


-- How many sellers are there? How many Tech sellers are there? What percentage of overall sellers are Tech sellers?

select
	distinct(count(*))
from
	sellers;
    
-- 3095

select
	 COUNT(DISTINCT sellers.seller_id) AS tech_sellers
from
	sellers
left join order_items
on sellers.seller_id = order_items.seller_id
left join products
on products.product_id = order_items.product_id
WHERE products.product_category_name IN ("audio", "electronicos", "informatica_acessorios", "pc_gamer", "pcs", "tablets_impressao_imagem");

-- 309


SELECT 309 / 3095 * 100;
-- 9.98%

-- What is the total amount earned by all sellers? What is the total amount earned by all Tech sellers?

SELECT 
	SUM(price), SUM(freight_value)
FROM 
	order_items;
 -- earnings: 13,591,643.70, freight costs: 2,251,909.54
 
 SELECT SUM(price) - SUM(freight_value) AS true_total_earnings
FROM order_items;
-- earning_total: 11,339,734.16 

SELECT 
	SUM(price) - SUM(freight_value) AS tech_seller_earnings
FROM order_items
	JOIN products
	ON products.product_id = order_items.product_id
WHERE products.product_category_name IN ("audio", "electronicos", "informatica_acessorios", "pc_gamer", "pcs", "tablets_impressao_imagem");

-- tech seller earlings = 1030455


-- Can you work out the average monthly income of all sellers? 
SELECT 
	(SUM(order_items.price) - SUM(order_items.freight_value))/TIMESTAMPDIFF(month, MIN(orders.order_purchase_timestamp), MAX(orders.order_delivered_customer_date)) AS avg_monthly_income
FROM order_items
	JOIN orders
    ON orders.order_id = order_items.order_id;

-- average monthly income = 453589.3

-- Can you work out the average monthly income of all Tech sellers?    
SELECT (SUM(order_items.price) - SUM(order_items.freight_value)) / TIMESTAMPDIFF(month, MIN(orders.order_purchase_timestamp), MAX(orders.order_delivered_customer_date)) AS avg_tech_monthly_income
FROM order_items
	JOIN products
	ON products.product_id = order_items.product_id
		JOIN orders
		ON orders.order_id = order_items.order_id
WHERE products.product_category_name IN ("audio", "electronicos", "informatica_acessorios", "pc_gamer", "pcs", "tablets_impressao_imagem");

-- average tech monthly income = 44802

-- Can you work out the average monthly income per tech seller? 
select 44802 / 309 ;
-- 144.9

-- What’s the average time between the order being placed and the product being delivered?
SELECT AVG(DATEDIFF(order_delivered_customer_date, order_purchase_timestamp)) AS AVG_Delivery_Time
FROM orders;

-- average delivery time = 12.5

-- How many orders are delivered on time vs orders delivered with a delay?

select
	*
from orders;

SELECT
	CASE
		WHEN DATE(order_delivered_customer_date) <= DATE(order_estimated_delivery_date) THEN "on time"
        ELSE "Delayed"
	END AS delivery_status,
    COUNT(order_id)
FROM orders
WHERE order_status = "delivered"
GROUP BY delivery_status;
-- on-time: 89,805, delayed: 6673 --> 6.9%