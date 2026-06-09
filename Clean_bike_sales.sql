	DROP TABLE IF EXISTS raw_sales;

CREATE TABLE raw_sales (
    sales_order          VARCHAR(50),
    transaction_date     VARCHAR(50),
    transaction_day      VARCHAR(50),
    transaction_month    VARCHAR(50),
    transaction_year     VARCHAR(50), -- This was the missing column!
    customer_age         VARCHAR(50),
    age_group            VARCHAR(50),
    customer_gender      VARCHAR(50),
    country              VARCHAR(100),
    "state"                VARCHAR(100), -- Fixed your "sate" typo here too
    product_category     VARCHAR(100),
    sub_category         VARCHAR(100),
    product_description  VARCHAR(255),
    order_quantity       VARCHAR(50),
    unit_cost            VARCHAR(50),
    unit_price           VARCHAR(50),
    profit               VARCHAR(50),
    "cost"                 VARCHAR(50),
    revenue              VARCHAR(50)
);

select * from raw_sales;

--Missing values
select 
	count(*) - count(sales_order) as missing_orders,
	count(*) - count(transaction_day) as missing_day,
	count(*) - count(customer_age) as missing_age,
	count(*) - count(age_group) as missing_age_group,
	count(*) - count(customer_gender) as missing_genders,
	count(*) - count(product_category) as missing_category,
	count(*) - count(sub_category) as missing_sub_cat,
	count(*) - count(order_quantity) as missing_quantity,
	count(*) - count(unit_cost) as missing_cost,
	count(*) - count(unit_price) as missing_price,
	count(*) - count(profit) as missing_profit,
	count(*) - count("cost") as missing_total_costs,
	count(*) - count(revenue) as missing_revenue
from raw_sales;
--Age group, quantity, day, unit_cost, cost, revenue 

--Duplicate files
select sales_order, count(*) from raw_sales
group by sales_order
having count(*) > 1;
--2 duplicates

--consistency check
select distinct transaction_month from raw_sales;
select distinct country from raw_sales;
select distinct "state" from raw_sales;

--inconsistency

--with unique_rows as (select distinct * from raw_sales)
--select *, row_number() over(order by sales_order) as "id" 
--from unique_rows;

drop view cleaned_sales;
create or replace view cleaned_sales as

with unique_rows as 
	(select distinct 
		LTRIM(sales_order, '0') as sales_order, 
		transaction_date, 
		
		case
			when transaction_day = '' or transaction_day is null then '5'
			else transaction_day
		end as transaction_day,
		
		case
			when transaction_month = 'Decmber' then 'December'
			else transaction_month
		end as transaction_month,
		
		transaction_year,
		customer_age,
		case
			when customer_age::int > 34 then 'Adult(35-64)'
			else age_group
		end as age_group,
		
		customer_gender, 
		REGEXP_REPLACE(TRIM(country), '\s+', ' ') AS country,
		trim("state") as "state",
		product_category,
		sub_category,
		product_description,
		order_quantity,
		
		trim(replace(replace(unit_cost,'$',''),',','')) as unit_cost,
		
		trim(replace(replace(unit_price,'$',''),',','')) as unit_price,
		
		trim(replace(replace(profit,'$',''),',','')) as profit,
		
		trim(replace(replace("cost",'$',''),',','')) as "cost",
		
		trim(replace(replace(revenue,'$',''),',','')) as revenue
	from raw_sales),

	calculations as (select 
		sales_order,
		transaction_date,
		transaction_day,
		transaction_month,
		transaction_year, 
		customer_age,
		age_group,
		customer_gender,
		country,
		"state",
		product_category,
		sub_category, 
		product_description,
		
		-- 1. ORDER QUANTITY
        CASE
            WHEN order_quantity = '' OR order_quantity IS NULL THEN
                ((unit_price::decimal - unit_cost::decimal)/ NULLIF(profit::decimal, 0))::int
            ELSE order_quantity::int
        -- Note: If you do math within Step 1, remember to wrap these in your TRIM(REPLACE()) blocks!
        END AS order_quantity,
        
        -- 2. UNIT COST
        CASE 
            WHEN unit_cost = '' OR unit_cost = '0.00' OR unit_cost IS NULL THEN 
                (unit_price::decimal - (profit::decimal / NULLIF(order_quantity::decimal, 0)))::decimal(10,2)
            ELSE unit_cost::decimal(10,2)
        END AS unit_cost,

        -- 3. UNIT PRICE
        CASE
            WHEN unit_price = '' OR unit_price = '0.00' OR unit_price IS NULL THEN 
                (revenue::decimal / NULLIF(order_quantity::int, 0))::decimal(10,2)
            ELSE unit_price::decimal(10,2)
        END AS unit_price,

        -- 4. PROFIT
        CASE 
            WHEN profit = '' OR profit = '0.00' OR profit IS NULL THEN
                (revenue::decimal - cost::decimal)::decimal(10,2)
            ELSE profit::decimal(10,2)
        END AS profit,

        -- 5. TOTAL COST
        CASE 
            WHEN cost = '' OR cost = '0.00' OR cost IS NULL THEN
                coalesce(
					(((unit_price::decimal - unit_cost::decimal)/nullif(profit::decimal, 0))*unit_cost::decimal)::decimal(10,2),
					(revenue::decimal - profit::decimal)::decimal(10,2),
					1::decimal(10,2)
				)
            ELSE cost::decimal(10,2)
        END AS cost,

        -- 6. REVENUE
        CASE
            WHEN revenue = '' OR revenue = '0.00' OR revenue IS NULL THEN 
                coalesce(
					(profit::decimal + "cost"::decimal)::decimal(10,2),
					(((unit_price::decimal - unit_cost::decimal)/nullif(profit::decimal, 0))+unit_cost::decimal)::decimal(10,2),
					1::decimal(10,2)
				)
            ELSE revenue::decimal(10,2)
        END AS revenue
		from unique_rows)

select row_number() over(order by sales_order) as "id", sales_order,

TO_DATE(transaction_date, 'MM/DD/YYYY') AS transaction_date,
transaction_day::int as transaction_day,
transaction_month,
transaction_year::int as transaction_year,

customer_age::int as customer_age,
age_group,
customer_gender,

Country,
"state",
product_category,
sub_category,
product_description,

order_quantity::int as order_quantity,
unit_cost::decimal(10,2) as unit_cost,
unit_price::decimal(10,2) as unit_price,
profit::decimal(10,2) as profit,
"cost"::decimal(10,2) as "cost",
revenue::decimal(10,2) as revenue

from calculations;

select * from cleaned_sales;

select distinct country from cleaned_sales;
