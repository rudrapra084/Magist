USE magist123;

select
*
from orders;

#1 How many orders are there in the dataset? 10K
SELECT 
    Count(*) as Orders_Count
FROM
    orders
;

select
	*
From
	orders;
    
#2   Are orders actually delivered? YES
SELECT 
    order_status, 
    COUNT(*) AS orders
FROM
    orders
GROUP BY order_status;


#3 Is Magist having user growth? Yes
SELECT
	year(order_purchase_timestamp) as year,
    month(order_purchase_timestamp) as month,
    count(customer_id)
from
	orders
group by
	year, month
order by
	year, month;

#4 How many products are there in the products table?    
SELECT 
    COUNT(DISTINCT product_id) AS products_count
FROM
    products;


select
	*
from
	products;
    
#5 Which are the categories with most products?
SELECT 
    product_category_name, 
    COUNT(DISTINCT product_id) AS number_of_products
FROM
    products
GROUP BY product_category_name
ORDER BY COUNT(product_id) DESC;

select product_category_name_english,
count(*) as product_count 
from products
join product_category_name_translation using (product_category_name)
group by product_category_name
order by product_count desc;

#6. How many of those products were present in actual transactions?
SELECT 
	count(DISTINCT product_id) AS number_of_products
FROM
	order_items;

# 7. What’s the price for the most expensive and cheapest products?
select
	max(price),
    min(price)
from
	order_items;

#8. What are the highest and lowest payment values?
select
	*
from
	order_payments;
    
SELECT 
	MAX(payment_value) as highest,
    MIN(payment_value) as lowest
FROM
	order_payments;
    
#Maximum someone has paid for an order
select
	sum(payment_value)
from
	order_payments
group by
	order_id
order by
	order_id desc;
	