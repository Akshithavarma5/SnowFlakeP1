create warehouse SALES_WH
WITH
WAREHOUSE_SIZE = 'XSMALL'
AUTO_SUSPEND = 60
AUTO_RESUME = TRUE;
show warehouses;
use warehouse SALES_WH;
create database CUSTOMER_SALES_DB;
use database CUSTOMER_SALES_DB;
create schema SALES_SCHEMA;
use schema SALES_SCHEMA;

CREATE FILE FORMAT CSV_FORMAT
TYPE = 'CSV'
FIELD_DELIMITER = ','
SKIP_HEADER = 1
FIELD_OPTIONALLY_ENCLOSED_BY = '"';
show file formats;

create stage SALES_STAGE
FILE_FORMAT = CSV_FORMAT;
show stages;

list @SALES_STAGE;

create table CUSTOMERS (
    customer_id NUMBER,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100),
    phone VARCHAR(20),
    address VARCHAR(100)
);

create table FOODITEMS (
    food_id NUMBER,
    name VARCHAR(100),
    price NUMBER(10,2),
    category VARCHAR(50),
    availability VARCHAR(20)
);

create table ORDERS (
    order_id NUMBER,
    customer_id NUMBER,
    food_id NUMBER,
    quantity NUMBER,
    order_date TIMESTAMP_NTZ,
    status VARCHAR(30),
    total_amount NUMBER(10,2)
);

show tables;

COPY INTO CUSTOMERS
FROM @SALES_STAGE/customers.csv
FILE_FORMAT = CSV_FORMAT;

COPY INTO FOODITEMS
FROM @SALES_STAGE/fooditems.csv
FILE_FORMAT = CSV_FORMAT;

COPY INTO ORDERS
FROM @SALES_STAGE/orders.csv
FILE_FORMAT = CSV_FORMAT;

select * from Customers;
select * from FoodItems;
select * from Orders;

select
    customer_id as "Customer ID",
    first_name as "First Name",
    last_name as "Last Name",
    email as "Email",
    address as "City"
from customers;

select * from FoodItems;
select * from Orders;

select
    c.customer_id as "Customer ID",
    concat(c.first_name, ' ', c.last_name) as "Customer Name",
    sum(o.total_amount) as "Total Spent"
from customers c
join orders o
    on c.customer_id = o.customer_id
group by
    c.customer_id,
    c.first_name,
    c.last_name
order by c.customer_id;

select
    c.customer_id as "Customer ID",
    concat(c.first_name, ' ', c.last_name) as "Customer Name",
    sum(o.total_amount) as "Total Spent"
from customers c
join orders o
    on c.customer_id = o.customer_id
group by
    c.customer_id,
    c.first_name,
    c.last_name
order by sum(o.total_amount) desc
limit 1;

select
    sum(total_amount) as "Total Revenue"
from orders;

select
    f.category as "Category",
    sum(o.total_amount) as "Revenue"
from orders o
join fooditems f
    on o.food_id = f.food_id
group by f.category
order by sum(o.total_amount) desc;

select
    status as "Order Status",
    sum(total_amount) as "Revenue"
from orders
group by status
order by sum(total_amount) desc;

select
    rank() over (order by sum(o.total_amount) desc) as "Rank",
    concat(c.first_name, ' ', c.last_name) as "Customer Name",
    sum(o.total_amount) as "Total Spent"
from customers c
join orders o
    on c.customer_id = o.customer_id
group by
    c.customer_id,
    c.first_name,
    c.last_name
order by "Rank"
limit 3;

select
    c.customer_id as "Customer ID",
    concat(c.first_name, ' ', c.last_name) as "Customer Name",
    count(o.order_id) as "Orders Placed"
from customers c
join orders o
    on c.customer_id = o.customer_id
group by
    c.customer_id,
    c.first_name,
    c.last_name
order by c.customer_id;

select
    order_id as "Order ID",
    customer_id as "Customer ID",
    food_id as "Food ID",
    status as "Status",
    total_amount as "Total Amount"
from orders
where status = 'Delivered'
order by order_id;

select
    o.order_id as "Order ID",
    concat(c.first_name, ' ', c.last_name) as "Customer Name",
    o.order_date as "Order Date",
    o.status as "Status",
    o.total_amount as "Total Amount"
from orders o

join customers c
    on o.customer_id = c.customer_id
where o.order_date >= '2026-07-13'
order by o.order_id;

create or replace view customer_sales_report as
select
    c.customer_id as "Customer ID",
    concat(c.first_name, ' ', c.last_name) as "Customer Name",
    sum(o.total_amount) as "Total Amount Spent"
from customers c
join orders o
    on c.customer_id = o.customer_id
group by
    c.customer_id,
    c.first_name,
    c.last_name;
select *
from customer_sales_report;

select *
from customer_sales_report
order by "Total Amount Spent" desc;

select
    "Customer Name",
    avg("Total Amount Spent") as "Average Amount Spent"
from customer_sales_report
group by "Customer Name";