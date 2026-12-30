CREATE TABLE raw_online_retail (
    InvoiceNo VARCHAR(20),
    StockCode VARCHAR(20),
    Description TEXT,
    Quantity INT,
    InvoiceDate TIMESTAMP,
    UnitPrice NUMERIC(10, 2),
    CustomerID INT,
    Country VARCHAR(100)
);

COPY raw_online_retail
FROM 'C:\Users\Public\Online Retail.csv'
DELIMITER ','
CSV HEADER;

-- Understanding the dataset
-- total no of rows
select count(*)as no_of_rows
from raw_online_retail
-- 541909

-- total no of customers
select count(distinct(CustomerId))as total_customers
from raw_online_retail
--4372

-- total no of orders
select count(distinct trim(InvoiceNo))as total_orders
from raw_online_retail
--25900
-- range of date
select 
min(invoicedate)as oldest_date,
max(invoicedate)as newest_date
from raw_online_retail
-- "2010-12-01 08:26:00"||2011-12-09 12:50:00"

-- customer contribution over countries
select
country,
count(distinct customerid)as total_customers
from raw_online_retail
group by country
order by total_customers desc

--"United Kingdom"	3950
"Germany"	95
"France"	87
"Spain"	31
"Belgium"	25
"Switzerland"	21
"Portugal"	19
"Italy"	15
"Finland"	12
"Austria"	11
"Norway"	10
"Australia"	9
"Channel Islands"	9
"Denmark"	9
"Netherlands"	9
"Japan"	8
"Cyprus"	8
"Sweden"	8
"Poland"	6
"Greece"	4
"Israel"	4
"USA"	4
"Canada"	4
"Unspecified"	4
"EIRE"	3
"Bahrain"	2
"United Arab Emirates"	2
"Malta"	2
"Iceland"	1
"Saudi Arabia"	1
"Singapore"	1
"European Community"	1
"RSA"	1
"Brazil"	1
"Lithuania"	1
"Lebanon"	1
"Czech Republic"	1
"Hong Kong"	0


--Data quaity and data cleaning check
--No of rows where customer_id is null
select 
count(*)as without_customer_id
from raw_online_retail
where customerid is null
--135080


-- find duplicate records
SELECT
    InvoiceNo,
    StockCode,
    CustomerID,
	description,
    InvoiceDate,
    COUNT(*) AS duplicate_count
FROM raw_online_retail
GROUP BY
    InvoiceNo,
    StockCode,
    CustomerID,
	description,
    InvoiceDate
HAVING COUNT(*) > 1
order by duplicate_count desc

-- find no of rows where quantity is less than zero
select count(*)as neagative_quantity_count
from raw_online_retail
where quantity < 0;

-- find total no of cancelled orders
select count(*)as cancelled_orders
from raw_online_retail
where invoiceno like 'C%'

--negative unitprice
select count(*)as neagative_unitprice
from raw_online_retail
where unitprice < 0


-- creating a clean table with all necessary flags according to transaction
CREATE TABLE cleaned_online_retail AS
WITH dedup_data AS (
    SELECT DISTINCT
        TRIM(InvoiceNo) AS invoice_no,
        TRIM(StockCode) AS stock_code,
        TRIM(REGEXP_REPLACE(COALESCE(Description, ''), '\s+', ' ', 'g')) AS description,
        Quantity AS quantity,
        InvoiceDate AS invoice_date,
        UnitPrice AS unit_price,
        CustomerID AS customer_id,
        COALESCE(NULLIF(TRIM(Country), ''), 'Unspecified') AS country
    FROM raw_online_retail
)
SELECT
    invoice_no,
    stock_code,
    NULLIF(description, '') AS description,
    quantity,
    invoice_date,
    unit_price,
    (quantity * unit_price) AS line_total,
    customer_id,
    CASE
        WHEN customer_id IS NULL THEN 'Missing Customer ID'
        ELSE 'Known Customer'
    END AS customer_status,
    country,

    -- Priority-wise Filtration
    CASE
        -- Priority 1: Negative UnitPrice (e.g., Adjust bad debt)
        WHEN unit_price < 0
            THEN 'Accounting Adjustment'

        -- Priority 2: InvoiceNo starting with 'C' (Cancelled / Return)
        WHEN invoice_no LIKE 'C%'
            THEN 'Cancelled'

        -- Priority 3: Non-product / charge StockCodes (excluding paid gift_0001_% vouchers)
        WHEN UPPER(stock_code) IN (
                'POST', 'DOT', 'M', 'BANK CHARGES',
                'C2', 'D', 'S', 'AMAZONFEE', 'CRUK', 'B', 'PADS'
             )
          OR (stock_code LIKE 'gift\_%' ESCAPE '\' AND unit_price = 0)
            THEN 'Adjustment'

        -- Priority 4: Zero UnitPrice (Stock adjustment vs Free/Promo/Zero-price)
        WHEN unit_price = 0 AND quantity < 0
            THEN 'Zero Price Stock Adjustment'
        WHEN unit_price = 0
            THEN 'Zero Price'

        -- Priority 5: Remaining negative Quantity (without 'C' or non-product or zero price)
        WHEN quantity < 0
            THEN 'Negative Quantity'

        -- Priority 6: Abnormal Description (blank, ?, damage, missing, wrong code, etc.)
        WHEN description IS NULL
          OR description = ''
          OR description ~ '^[\?\*\.\-\s]+$'
          OR LOWER(description) IN (
                'check', 'stock check', 'missing', 'damage',
                'damaged', 'damages', 'thrown away', 'adjustment'
             )
          OR description ~* '(\?|wrong|missing|damag|thrown away|bad debt|historic computer|wet pallet|mouldy)'
            THEN 'Abnormal Description'

        -- Priority 7: Everything else is clean & valid
        ELSE 'Genuine Transaction'
    END AS remarks

FROM dedup_data;
select * from cleaned_online_retail


--Exploratory data analysis

--Gross revenue
select round(sum(line_total),2)as Gross_revenue
from cleaned_online_retail
where remarks = 'Genuine Transaction'

--Net revenue
with gross as(select round(sum(line_total),2)as Gross_revenue
from cleaned_online_retail
where remarks = 'Genuine Transaction')

select ((select gross_revenue from gross) + round(sum(line_total),2))as net_revenue
from cleaned_online_retail
where remarks = 'Cancelled'

--monthly revenue trend
select TO_CHAR(invoice_date, 'YYYY-MM')as dates,
sum(case when remarks = 'Genuine Transaction' then line_total else 0 end )as gross_monthly_revenue,
sum(case when remarks = 'Cancelled' then line_total else 0 end )as monthly_cancelled,
sum(case when remarks in ('Genuine Transaction','Cancelled') then line_total else 0 end )as net_monthly_revenue
from cleaned_online_retail
group by dates
order by dates asc


--AOV (average order value)
select
	round(
		sum(line_total)/count(distinct invoice_no)
		,2)
	as average_order_value
from
cleaned_online_retail
where remarks = 'Genuine Transaction'

--top 10 revenue generating customers
select 
	customer_id,
	count(distinct case when remarks = 'Genuine Transaction' then invoice_no end )as total_transactions,
	count(distinct case when remarks = 'Cancelled' then invoice_no end )as cancelled_transactions,
	coalesce(sum(case when remarks = 'Genuine Transaction' then line_total end),0)as gross_spent,
	ABS(coalesce(sum(case when remarks = 'Cancelled' then line_total end), 0)) as cancelled_value,
	coalesce(sum(case when remarks = 'Genuine Transaction' then line_total end), 0)
	+ coalesce(sum(case when remarks = 'Cancelled' then line_total end), 0) AS net_spent
	
from cleaned_online_retail
where
	customer_status = 'Known Customer' 
group by 
	customer_id
order by net_spent desc limit 10


--top 10 revenue generating products
select 
stock_code,
max(description)as product_description,
sum(case when remarks = 'Genuine Transaction' then quantity else 0 end)as quantity_sold,
ABS(sum(case when remarks = 'Cancelled' then quantity else 0 end))as quantity_cancelled,
sum(quantity)as net_units_sold,
round(sum(line_total),2)as revenue
from cleaned_online_retail
where remarks in ('Genuine Transaction','Cancelled')
group by stock_code,description
order by revenue desc limit 10

--Repeat vs one time customer
with customer_orders as(

	select
	customer_id,
	count(distinct invoice_no)as total_orders
	from
	cleaned_online_retail
	where remarks = 'Genuine Transaction' and customer_id is not null
	group by customer_id
	
)


select 
case when total_orders = 1 then 'One Time Customer'
	else 'Repeat'
end as customer_type,
count(*)as customers
from customer_orders
group by customer_type

-- country wise revenue
select 
country,
sum(case when remarks in ('Genuine Transaction','Cancelled')then line_total else 0 end)as total_revenue
from cleaned_online_retail
group by country
order by total_revenue desc


--RFM analysis And customer segmentation
create table customer_rfm as
with snapshot as(
select 
max(invoice_date)::date + interval '1 day' as snapshot_date
from
cleaned_online_retail
),

rfm_raw as
(select
c.customer_id,
(s.snapshot_date::date - max(case when remarks = 'Genuine Transaction'then c.invoice_date::date end))as recency,
count(distinct case when remarks = 'Genuine Transaction' then invoice_no end)as frequency,
round(sum(case when remarks in ('Genuine Transaction','Cancelled')then line_total else 0 end),2)as monetary
from
cleaned_online_retail c
cross join snapshot s
where c.customer_id is not null and c.remarks in ('Genuine Transaction','Cancelled')
group by 
c.customer_id,
s.snapshot_date
having count(distinct case when remarks = 'Genuine Transaction' then invoice_no end) > 0),

rfm_segment as
(select
customer_id,
recency,
frequency,
monetary,
ntile(5)over(order by recency desc)as r_score,
ntile(5)over(order by frequency asc)as f_score,
case
	when monetary <= 0 then 1
	else ntile(5)over(order by case when monetary > 0 then monetary end asc)
end as m_score
from rfm_raw)

select 
customer_id,
recency,
frequency,
monetary,
r_score,
f_score,
m_score,
(r_score::text || f_score::text || m_score::text)as rfm,
case
	when monetary < 0 then 'Net Return'
	when monetary = 0 then 'Zero Net Spend'
	when r_score >= 4 and f_score >= 4 and m_score >= 4 then 'Champions'
	when r_score >= 3 and f_score >= 4 then 'Loyal Customers'
	when r_score >=4 and f_score between 2 and 3 then 'Potential Loyalists'
	when r_score <= 2 and f_score >= 4 and m_score >= 3 then 'At Risk'
	when r_score <= 2 and f_score <= 2 and m_score <= 2 then 'Lost'
	else 'Ocassional'
end as customer_segment
from rfm_segment
order by monetary desc

--segment wise no of customers
select 
customer_segment,
count(*)as customer_count
from 
customer_rfm
group by customer_segment
order by customer_count desc

--segment wise revenue contribution
select
customer_segment,
count(*) as no_of_customers,
round(sum(monetary),2)as revenue_contribution
from 
customer_rfm
group by customer_segment
order by revenue_contribution desc

--or

select 
customer_segment,
round(sum(monetary),2)as revenue_contribution,
round(
sum(monetary)*100.0/
sum(sum(monetary)) over()
,2)as perc_contribution
from 
customer_rfm
group by customer_segment
order by revenue_contribution desc

--customer retention analysis 

-- high value customers at risk segment
select 
customer_id,
recency,
frequency,
monetary
from 
customer_rfm
where customer_segment = 'At Risk'
order by monetary desc

--revenue generated by customers At risk segment
select
count(*)as at_risk_customers,
round(sum(monetary),2)as at_risk_revenue
from customer_rfm
where customer_segment = 'At Risk'

-- high value inactive customers
select 
customer_id,
recency,
frequency,
monetary
from 
customer_rfm
where 
recency between 70 and 110
and
frequency >= 5 
order by monetary desc

-- revenue generated by one time customer
select
count(*)as one_time_customer,
sum(monetary)as revenue
from 
customer_rfm
where frequency = 1

--repeat customer rate
select 
count(case when frequency >1 then 1 end)as repeat_customer,
count(*)as total_customer,
round(
count(case when frequency > 1 then 1 end)*100.0
/
count(*)
,2)as repeat_customer_perc
from 
customer_rfm


--average days between purchases
with daily_orders as(
	select distinct
	customer_id,
	invoice_date::date as order_date
	from
	cleaned_online_retail
	where customer_id is not null
		and
		remarks = 'Genuine Transaction'
),
gaps as(
	select
	customer_id,
	order_date - lag(order_date)over(partition by customer_id order by order_date)as gap_days
	from daily_orders
)
select 
	customer_id,
	count(*)+1 as total_puschase_days,
	round(avg(gap_days),1)as avg_days_between_purchases
from gaps
where gap_days is not null
group by customer_id
order by avg_days_between_purchases asc






--total cancellation invoices
select 
country,
count(*) total_cancelled_orders
from 
cleaned_online_retail
where invoice_no like 'C%'
group by country


--most returned products
with product_stats as (
select
stock_code,
max(description) as description,
abs(sum(case when remarks = 'Cancelled' then quantity else 0 end)) as returned_qty,
count(distinct case when remarks = 'Cancelled' then invoice_no end) as return_invoices,
abs(round(sum(case when remarks = 'Cancelled' then line_total else 0 end), 2)) as returned_value,
sum(case when remarks = 'Genuine Transaction' then quantity else 0 end) as sold_qty
from cleaned_online_retail
where stock_code is not null
group by stock_code
)
select
stock_code,
description,
returned_qty,
return_invoices,
returned_value,
sold_qty,
round(
returned_qty * 100.0 / nullif(sold_qty + returned_qty, 0),
2
) as return_rate_pct
from product_stats
where returned_qty > 0
order by returned_qty desc
limit 20;


select count(*) from cleaned_online_retail


select * from customer_rfm
