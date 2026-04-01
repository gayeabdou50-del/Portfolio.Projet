USE Portfolio_Projet_SQL 

-- Explorez tous les objets de la base de données

SELECT * FROM INFORMATION_SCHEMA.TABLES

-- Explorez toutes les colonnes de la base de données

SELECT * FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME= 'dim_customers' 


-- Cherchez tous les pays d'origine de nos clients

SELECT DISTINCT country FROM gold.dim_customers

-- Explorez toutes les catégories de la catégorie « Les principales divisions »

SELECT DISTINCT category FROM gold.dim_products

SELECT DISTINCT subcategory FROM gold.dim_products

SELECT DISTINCT product_name FROM gold.dim_products

SELECT DISTINCT category, subcategory, product_name FROM gold.dim_products
ORDER BY 1,2,3


-- EXPLORATION DES DATES
-- Trouvez la date de la première et de la dernière commande

SELECT 
MIN(order_date) As first_order_date,
MAX(order_date) As last_order_date
FROM gold.fact_sales

-- Combien d'années de ventes sont disponibles ? 

SELECT 
MIN(order_date) As first_order_date,
MAX(order_date) As last_order_date,
DATEDIFF(year, MIN(order_date), MAX(order_date)) As order_range_years
FROM gold.fact_sales


-- Trouvez le client le plus jeune et le client le plus âgé

SELECT 
MIN(birthdate) As oldest_birthdate,
MAX(birthdate) As youngest_birthdate
FROM gold.dim_customers 

SELECT 
MIN(birthdate) As oldest_birthdate,
DATEDIFF(year, MIN(birthdate), GETDATE()) As oldest_age,
MAX(birthdate) As youngest_birthdate,
DATEDIFF(year, MAX(birthdate), GETDATE()) As youngest_age
FROM gold.dim_customers 



-- MESURES EXPLORATION

--Trouver le total des ventes

SELECT 
SUM(sales_amount) As total_sales
FROM gold.fact_sales

-- combien d'articles sont vendus

SELECT 
SUM(quantity) As total_quantity
FROM gold.fact_sales

-- Trouvez le prix de vente moyen

SELECT 
AVG(price) As avg_price
FROM gold.fact_sales

-- Trouvez le nombre total de commandes

SELECT 
COUNT(order_number) As total_orders
FROM gold.fact_sales

SELECT 
COUNT(DISTINCT order_number) As total_orders
FROM gold.fact_sales

--  le nombre total de produits

SELECT 
COUNT(product_key) As total_products
FROM gold.dim_products

SELECT 
COUNT(DISTINCT product_key) As total_products
FROM gold.dim_products

-- le nombre total de clients

SELECT 
COUNT(customer_key) As total_products
FROM gold.dim_customers

SELECT 
COUNT(DISTINCT customer_key) As total_customers
FROM gold.dim_customers


-- Rapport présentant tous les indicateurs clés de l'entreprise.

SELECT 'Total Sales' As measure_name, SUM(sales_amount) As measure_value FROM gold.fact_sales
UNION ALL
SELECT 'Total quantity', SUM(quantity) FROM gold.fact_sales
UNION ALL
SELECT 'Average Price', AVG(price) FROM gold.fact_sales
UNION ALL
SELECT 'Total Nr.Orders', COUNT(DISTINCT order_number) FROM gold.fact_sales
UNION ALL
SELECT 'Total Nr.Products', COUNT(DISTINCT product_key) FROM gold.dim_products
UNION ALL
SELECT 'Total Nr.Customers', COUNT(DISTINCT customer_key) FROM gold.dim_customers



-- AMPLEUR
-- Le nombre total de clients par pays

SELECT 
country,
COUNT(customer_key) As total_customers
FROM gold.dim_customers
GROUP BY country
ORDER BY total_customers DESC 

-- Le nombre total de clients par sexe

SELECT 
gender,
COUNT(customer_key) As total_customers
FROM gold.dim_customers
GROUP BY gender
ORDER BY total_customers DESC 

-- Le nombre total de produits par catégorie

SELECT 
category,
COUNT(product_key) As total_products
FROM gold.dim_products
GROUP BY category
ORDER BY total_products DESC 

-- Quel est le coût moyen dans chaque catégorie ?

SELECT 
category,
AVG(cost) As avg_cost
FROM gold.dim_products
GROUP BY category
ORDER BY avg_cost DESC 

-- Quels sont les chiffre d'affaires totaux générés pour chaque catégorie ?

SELECT 
p.category,
SUM(f.sales_amount) As total_revenue
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p
ON p.product_key=f.product_key
GROUP BY p.category
ORDER BY total_revenue DESC

-- Quel est le chiffre d'affaires total généré par chaque client ?

SELECT 
c.customer_key,
c.first_name,
c.last_name,
SUM(f.sales_amount) As total_revenue
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c
ON c.customer_key=f.customer_key
GROUP BY 
c.customer_key,
c.first_name,
c.last_name
ORDER BY total_revenue DESC


-- Quelle est la répartition des articles vendus dans les différents pays ?

SELECT 
c.country,
SUM(f.quantity) As total_sold_items
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c
ON c.customer_key=f.customer_key
GROUP BY c.country
ORDER BY total_sold_items DESC



--CLASSEMENT
 -- Quels sont les 5 produits qui génèrent le plus de revenus ?

SELECT TOP 5
p.product_name,
SUM(f.sales_amount) As total_revenue
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p
ON p.product_key=f.product_key
GROUP BY p.product_name
ORDER BY total_revenue DESC



-- Quels sont les 5 produits qui génèrent le moins de revenus ?

SELECT TOP 5
p.product_name,
SUM(f.sales_amount) As total_revenue
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p
ON p.product_key=f.product_key
GROUP BY p.product_name
ORDER BY total_revenue ASC 

--Rang produits

SELECT *
FROM (
SELECT
p.product_name,
SUM(f.sales_amount) As total_revenue,
ROW_NUMBER() OVER (ORDER BY SUM(f.sales_amount) DESC ) As rank_produits
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p
ON p.product_key=f.product_key
GROUP BY p.product_name)t
WHERE rank_produits <=5


--Trouvez les 10 clients ayant généré les revenus les plus élevés.

SELECT TOP 10
c.customer_key,
c.first_name,
c.last_name,
SUM(f.sales_amount) As total_revenue
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c
ON c.customer_key=f.customer_key
GROUP BY 
c.customer_key,
c.first_name,
c.last_name
ORDER BY total_revenue DESC


--les 3 clients ayant passé le moins de commandes

SELECT TOP 3
c.customer_key,
c.first_name,
c.last_name,
COUNT(DISTINCT order_number) As total_orders
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c
ON c.customer_key=f.customer_key
GROUP BY 
c.customer_key,
c.first_name,
c.last_name
ORDER BY total_orders ASC

















