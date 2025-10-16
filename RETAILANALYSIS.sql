create database retailanalysis;
use retailanalysis;
show tables;
select * from customer;
select * from prod_cat_info;
select * from transactions;
select count(*) as totalrecord from customer
union all
select count(*) as totalrecord from prod_cat_info
union all
select count(*) as totalrecord from transactions
union all
select sum(totalrecord) from (select count(*) as totalrecord from customer
union all
select count(*) as totalrecord from prod_cat_info
union all
select count(*) as totalrecord from transactions
) as grandtotal;
select * from transactions where Qty < 0 ;
SELECT *, STR_TO_DATE(DOB, '%d-%m-%Y') AS new FROM customer;
select *,str_to_date(tran_date,'%d-%m-%Y') as newdate from transactions;
select tran_date,str_to_date(tran_date,'%d-%m-%Y') as newdate ,day(str_to_date(tran_date,'%d-%m-%Y')) as days,
month(str_to_date(tran_date,'%d-%m-%Y')) as months ,year(str_to_date(tran_date,'%d-%m-%Y')) as years from transactions;


select * from prod_cat_info where prod_subcat="Diy";
-- most frequently used transaction
select Store_type,count(Store_type) as totaltransaction from transactions
 group by Store_type order by totaltransaction;
-- return product for each store type and total amount
select * from transactions where Qty<0;
select Store_type ,sum(total_amt) ,sum(Qty<0)  from transactions group by Store_type;
create view eshop1 as
select Store_type ,sum(total_amt) ,sum(Qty<0) from transactions where Store_type="e-Shop" group by Store_type;
select * from eshop1;
create view  teleshop1 as
select Store_type ,sum(total_amt) ,sum(Qty<0) from transactions where Store_type="TeleShop" group by Store_type;
select * from teleshop1;
create view  mbr1 as
select Store_type ,sum(total_amt) ,sum(Qty<0) from transactions where Store_type="MBR" group by Store_type;
select * from mbr1;
create view  flagship1 as
select Store_type ,sum(total_amt) ,sum(Qty<0) from transactions where Store_type="Flagship store" group by Store_type;
select * from flagship1;

-- count of male and female in customer
SELECT 
  COUNT(CASE WHEN Gender = 'M' THEN 1 END) AS male,
  COUNT(CASE WHEN Gender = 'F' THEN 1 END) AS female
FROM customer;
-- maximum number of count in which city
select city_code, count(city_code) as totalcity from customer group by city_code order by totalcity ;

-- sub category under book
select prod_cat,count(prod_subcat) as totalbook from prod_cat_info where prod_cat like 'Boo%' group by prod_cat;
-- max quantity order
select prod_cat_info.prod_cat,count(Qty) as totalqty from transactions
 left join prod_cat_info on transactions.prod_subcat_code=prod_cat_info.prod_sub_cat_code 
 group by prod_cat_info.prod_cat order by totalqty;



-- total revenue books and electronics
select prod_cat_info.prod_cat,sum(total_amt) as totalamount from transactions 
left join prod_cat_info on transactions.prod_cat_code=prod_cat_info.prod_cat_code and 
transactions.prod_subcat_code=prod_cat_info.prod_sub_cat_code 
where prod_cat_info.prod_cat="Books" or prod_cat_info.prod_cat="Electronics" group by prod_cat_info.prod_cat;



-- how many customers have >10 transaction 
select cust_id ,count(total_amt) as countamount from transactions
 where Qty> 0 group by cust_id having countamount >10;



-- combined revenue from electronic and clothing
select prod_cat_info.prod_cat,sum(total_amt) from transactions 
left join prod_cat_info on transactions.prod_cat_code=prod_cat_info.prod_cat_code and
 transactions.prod_subcat_code=prod_cat_info.prod_sub_cat_code 
 where Store_type = "Flagship store" and prod_cat in ("Clothing" ,"Electronics") group by prod_cat;
select 
  sum(case
        when prod_cat_info.prod_cat in('Clothing', 'Electronics') 
        then total_amt 
        else 0 
      end) as combined_total
from transactions
left join prod_cat_info 
  on transactions.prod_cat_code = prod_cat_info.prod_cat_code 
  and transactions.prod_subcat_code = prod_cat_info.prod_sub_cat_code
where Store_type = 'Flagship store';
-- total revenue genearted m]by male
select customer.Gender,prod_cat_info.prod_cat,prod_cat_info.prod_subcat,sum(total_amt) from customer
 left join transactions on customer.customer_Id=transactions.cust_id
 inner join prod_cat_info on transactions.prod_cat_code=prod_cat_info.prod_cat_code and 
 transactions.prod_subcat_code=prod_cat_info.prod_sub_cat_code 
 where Gender="M" and prod_cat ="Electronics" 
 group by customer.Gender,prod_cat_info.prod_cat,prod_cat_info.prod_subcat;



-- percentage of sales top 5 sub cat
select prod_subcat, sum(Qty),sum( case when Qty <0 then Qty end ) /(select sum(Qty) from transactions
 where Qty < 0 ), sum(total_amt),sum(total_amt)/(select sum(total_amt) from transactions) from transactions 
 left join prod_cat_info on  transactions.prod_cat_code=prod_cat_info.prod_cat_code and 
 transactions.prod_subcat_code=prod_cat_info.prod_sub_cat_code group by
 prod_subcat order by sum(total_amt) limit 5;



-- between 25-35 net revenue
select customer.customer_Id,STR_TO_DATE(DOB, '%d-%m-%Y') ,str_to_date(tran_date,'%d-%m-%Y'),sum(total_amt) from
 customer left join transactions on customer.customer_Id= transactions.cust_id
 where timestampdiff(year,str_to_date(DOB, '%d-%m-%Y') ,curdate()) between 25 and 35 and 
 str_to_date(tran_date,'%d-%m-%Y') between STR_TO_DATE('01-11-2013', '%d-%m-%Y') and STR_TO_DATE('30-11-2013', '%d-%m-%Y')
 group by customer.customer_Id,STR_TO_DATE(DOB, '%d-%m-%Y') ,str_to_date(tran_date,'%d-%m-%Y');




-- max return value in last 3 month
select prod_cat_info.prod_cat ,sum(total_amt) from transactions 
inner join prod_cat_info on prod_cat_info.prod_cat_code=transactions.prod_cat_code and
 prod_cat_info.prod_sub_cat_code=transactions.prod_subcat_code 
 where Qty <0 and str_to_date(tran_date,'%d-%m-%Y') between STR_TO_DATE('01-09-2013', '%d-%m-%Y') and
 STR_TO_DATE('30-11-2013', '%d-%m-%Y') group by prod_cat_info.prod_cat ;





-- sell max product by total amt and quantity
select transactions.Store_type , sum(total_amt),count(prod_cat) from transactions
 inner join prod_cat_info on prod_cat_info.prod_cat_code=transactions.prod_cat_code and 
 prod_cat_info.prod_sub_cat_code=transactions.prod_subcat_code group by 
 transactions.Store_type;



-- category avg revenue
select prod_cat_info.prod_cat ,avg(total_amt) from transactions
 inner join prod_cat_info on 
 prod_cat_info.prod_cat_code=transactions.prod_cat_code and 
 prod_cat_info.prod_sub_cat_code=transactions.prod_subcat_code group by 
 prod_cat_info.prod_cat having avg(total_amt) > (select avg(total_amt) from transactions);
 
 
 
 
-- avg and total on sub category top5
with ranked as (select prod_cat_info.prod_cat ,avg(total_amt),prod_cat_info.prod_subcat ,sum(total_amt),count(prod_cat),row_number() over(order by (prod_cat) desc ) as num from transactions
 inner join prod_cat_info on 
 prod_cat_info.prod_cat_code=transactions.prod_cat_code and 
 prod_cat_info.prod_sub_cat_code=transactions.prod_subcat_code group by 
 prod_cat_info.prod_cat ,prod_cat_info.prod_subcat) 
select * from ranked where num  between 1 and 5;