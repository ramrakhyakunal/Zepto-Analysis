--DROP TABLE IF EXISTS zepto;

CREATE TABLE ZEPTO(
SkuId SERIAL PRIMARY KEY,
Category varchar(120),
ProductName varchar(150) NOT NULL,
MRP numeric(8,2),
DiscountPercent numeric(5,2),
AvailableQuantity INTEGER,
DiscountedSellingPrice numeric(8,2),
WeightInGms INTEGER,
OutOfStock BOOLEAN,
Quantity INTEGER
);

----Data Exploration----

--Count of rows
select count(*) from zepto; -- 3732 rows

--Sample data
select * from zepto
LIMIT 10;

--Null Values
select * from zepto where 
Category is NULL or
ProductName  is NULL or
MRP is NULL or
DiscountPercent is NULL or
AvailableQuantity is NULL or
DiscountedSellingPrice is NULL or
WeightInGms is NULL or
OutOfStock is NULL or
Quantity  is NULL; -- No null found

--Different Category of Products
select distinct category 
from zepto
order by category; -- 14 Different Categories

--Products in stock vs out of stock
select outofstock, count(skuid)
from zepto
group by outofstock; -- 453 out of stock, 3279 in stock
 
--Duplicate Product Name
select productname, count(skuid) as NumberOfProducts
from zepto
GROUP by productname
having count(skuid) > 1
order by count(skuid) DESC; --1214 records are duplicate/ 
--can be there due to difference in 
--weight/size common in ecommerce data records. 



----Data Cleaning----

--Price Zero Products
select * 
from Zepto 
where mrp = 0 or discountedsellingprice = 0; -- 1 record

DELETE FROM ZEPTO WHERE mrp = 0 or discountedsellingprice = 0;

--Price Column Modification (Paise to Rupees)
update zepto
set mrp = mrp/100.0, 
discountedsellingprice = discountedsellingprice/100.0;




----Business Insights----

-- Q1. Find the top 10 best-value products based on the discount percentage.
select distinct productname , mrp, discountpercent
from zepto
order by DiscountPercent desc
limit 10;

--Q2.What are the Products with High MRP but Out of Stock
select distinct productname, mrp, outofstock 
from zepto
where outofstock = TRUE
order by MRP desc
Limit 100;

--Q3.Calculate Estimated Revenue for each category
select distinct category,
sum(discountedsellingprice*availablequantity)as revenue
from zepto
group by category
order by revenue desc;

-- Q4. Find all products where MRP is greater than ₹500 and discount is less than 10%.
SELECT DISTINCT name, mrp, discountPercent
FROM zepto
WHERE mrp > 500 AND discountPercent < 10
ORDER BY mrp DESC;

-- Q5. Identify the top 5 categories offering the highest average discount percentage.
select category, round(avg(discountpercent),2) as average
from zepto
group by category 
order by average desc
limit 5;

-- Q6. Find the price per gram for products above 100g and sort by best value.
select distinct productname, mrp, discountedsellingprice,
weightingms,round((discountedsellingprice/weightingms),2) as bestvalue
from zepto
WHERE weightingms >= 100 and weightingms <> 0
order by bestvalue;

--Q7.Group the products into categories like Low, Medium, Bulk.
select productname, weightingms, 
case when weightingms < 3000 then 'Low'
when weightingms < 6000 then 'Medium'
else 'Bulk' 
end as Categories
from zepto
order by Categories;

--Q8.What is the Total Inventory Weight Per Category 
select category, 
SUM(weightingms * AvailableQuantity) as TotalInventory
from zepto
group by category
order by TotalInventory;

