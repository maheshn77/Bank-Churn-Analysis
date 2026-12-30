use bank_crm;

-- Objective Questions -- 

-- O1.	What is the distribution of account balances across different regions?

with cte as (select c.GeographyID, count(c.customerid) as Customer_count, round(avg(b.balance),2) as average_balance,
sum(b.Balance) as Total_balance 
from customer_info c join bank_churn b
on c.CustomerId = b.customerid
group by c.GeographyID)

select g.geographylocation,  Customer_count,c.total_balance, average_balance 
from cte c join geography g on g.GeographyID = c.geographyid
;

-- O2. Identify the top 5 customers with the highest Estimated Salary in the last quarter of the year. 

select customerid, surname, estimatedsalary, bankdoj
from (select customerid, surname, estimatedsalary, bankdoj,
           dense_rank() over (order by estimatedsalary desc) as salary_rank from customer_info
    where quarter(bankdoj) = 4
) as q4
where salary_rank <= 5
order by salary_rank, customerid;

-- O3.	Calculate the average number of products used by customers who have a credit card. 

select avg(NumOfProducts) as average_number_of_products from bank_churn
where HasCrCard = 1;


-- O4.	Determine the churn rate by gender for the most recent year in the dataset.

select g.gendercategory,
			count(*)  as customers,
       sum(b.exited) as churned,
       round(100.0 * sum(b.exited) / count(*), 2) as churn_rate_pct
from customer_info c
join bank_churn b on b.customerid = c.customerid
join gender g   on g.genderid   = c.genderid
where year(c.bankdoj) = (select max(year(bankdoj)) from customer_info)
group by g.gendercategory
order by churn_rate_pct desc;

-- O5.	Compare the average credit score of customers who have exited and those who remain. (SQL)

select round(avg(case when exited = 1 then CreditScore end),0) as exited_avg_credit_score, 
 round(avg(case when exited = 0 then CreditScore end),0) as remained_avg_credit_score
 from bank_churn ;
 
 -- O6.	Which gender has a higher average estimated salary, and how does it relate to the number of active accounts? 
 
select g.gendercategory,
       count(*)  as customers,
       round(avg(c.estimatedsalary), 2)   as avg_salary,
       sum(b.isactivemember)  as active_raw,
       round(100.0 * sum(b.isactivemember) / count(*), 2)   as active_pct_raw,
       sum(b.isactivemember = 1 and b.exited = 0)  as active_corrected,
       round(100.0 * sum(b.isactivemember = 1 and b.exited = 0) / count(*), 2) as active_pct_corrected
from customer_info c
join bank_churn b on b.customerid = c.customerid
join gender g  on g.genderid   = c.genderid
group by g.gendercategory;
 
 -- O7.	Segment the customers based on their credit score and identify the segment with the highest exit rate.
 
 with cte as (select *, case when CreditScore between 750 and 850 then 'Great Score'
 when CreditScore between 650 and 749 then 'Good Score'
  when CreditScore between 450 and 649 then 'Average Score' else 'Below Average Score' end as Segment
 from bank_churn)
 
 select segment,  sum(exited) as churn, count(*) as customers,
round( 100 * sum(case when exited = 1 then 1 end) / count(*),2)  as exit_rate
 from cte 
 group by segment
 order by exit_rate desc;
 
 -- O8.	Find out which geographic region has the highest number of active customers with a tenure greater than 5 years. 
 
 select g.geographylocation,
	sum(b.isactivemember)  as active_raw,
       sum(b.isactivemember = 1 and b.exited = 0) as active_corrected,
       round(100.0 * sum(b.isactivemember = 1 and b.exited = 0) / count(*), 1) as active_pct_corrected
from customer_info c
join bank_churn b on b.customerid = c.customerid
join geography g on g.geographyid = c.geographyid
where b.tenure > 5
group by g.geographylocation
order by active_corrected desc;

-- O9. What is the impact of having a credit card on customer churn, based on the available data?

select cc.creditcategory,
count(*) as customers, sum(b.exited) as churned,
round(100.0 * sum(b.exited) / count(*), 2) as churn_rate_pct
from bank_churn b
join creditcard cc on cc.creditid = b.hascrcard
group by cc.creditcategory;

-- O10.	For customers who have exited, what is the most common number of products they have used?

select numofproducts, count(*) as churned_customers,
round(100.0 * count(*) / sum(count(*)) over (), 2) as pct_of_exits
from bank_churn
where exited = 1
group by numofproducts
order by churned_customers desc;

-- O11.	Examine the trend of customers joining over time and identify any seasonal patterns (yearly or monthly).
-- Prepare the data through SQL and then visualize it.

-- season rule: average monthly share = 100/12 ≈ 8.33%.
--   peak  = share >= 1.5x average (≈12.5%)
--   low   = share <= 2/3x average (≈5.5%)

with monthly as (
    select year(bankdoj)  as join_year, month(bankdoj) as join_month,
           count(*)  as customers
    from customer_info
    group by year(bankdoj), month(bankdoj)
),
shares as (
    select join_year, join_month, customers, sum(customers) over (partition by join_year) as year_total,
           100.0 * customers / sum(customers) over (partition by join_year) as pct
    from monthly
)
select join_year,join_month, customers, year_total,
       round(pct, 1) as pct_of_year,
       case when pct >= 1.5 * (100.0/12) then 'peak'
    when pct <= (2.0/3) * (100.0/12) then 'low'
            else 'normal' end as season
from shares
order by join_year, join_month;

-- O12.	Analyze the relationship between the number of products and the account balance for customers who have exited.

select numofproducts,
       count(*) as exited_customers,
       round(sum(balance), 2) as total_balance,
       round(avg(balance), 2) as avg_balance,
       round(avg(case when balance > 0 then balance end), 2) as avg_balance_nonzero,
       round(100.0 * sum(balance = 0) / count(*), 1) as pct_zero_balance
from bank_churn
where exited = 1
group by numofproducts
order by numofproducts;

-- O15.	Using SQL, write a query to find out the gender-wise average income of males and females in each geography id.
--  Also, rank the gender according to the average value. (SQL)

with cte as (select GeographyID, GenderID, 
round(avg(EstimatedSalary),2) as average_sal from customer_info
group by GeographyID, GenderID)

select g.GeographyLocation, gg.GenderCategory, c.average_sal,
rank() over(partition by g.GeographyLocation order by average_sal desc) as Rnk
from cte c join geography g on c.GeographyID = g.GeographyID
join gender gg on gg.genderid = c.genderid;

-- O16.	Using SQL, write a query to find out the average tenure of the people who have exited in each age bracket (18-30, 30-50, 50+).

select 
case when c.age between 18 and 30 then '18-30'
when c.age > 30 and c.age < 50 then '30-50'
else '50+' end as Age_bracket, round(avg(b.tenure),2) as average_tenure
 from customer_info c join bank_churn b on c.customerid = b.CustomerId
 where b.exited = 1
 group by case when c.age between 18 and 30 then '18-30'
when c.age > 30 and c.age < 50 then '30-50'
else '50+' end;

-- O19.	Rank each bucket of credit score as per the number of customers who have churned the bank.

with cte as (select 
case when CreditScore between 750 and 850 then 'Great Score'
 when CreditScore between 650 and 749 then 'Good Score'
  when CreditScore between 450 and 649 then 'Average Score' else 'Below Average Score' end as Score_bucket,
  count(*) as customer_count
  from bank_churn
  where Exited = 1
  group by case when CreditScore between 750 and 850 then 'Great Score'
 when CreditScore between 650 and 749 then 'Good Score'
  when CreditScore between 450 and 649 then 'Average Score' else 'Below Average Score' end) 
  
  select *, rank() over(order by customer_count desc) as rnk from cte;

-- O20.	According to the age buckets find the number of customers who have a credit card. 
-- Also retrieve those buckets that have lesser than average number of credit cards per bucket.

with bucket as (
    select case when c.age between 18 and 30 then '18-30'
              when c.age > 30 and c.age < 50 then '30-50'
                else '50+' end as age_bracket,
           count(*) as customers,
          sum(b.hascrcard) as card_holders
    from customer_info c
     join bank_churn b on b.customerid = c.customerid
    group by age_bracket
)
, with_avg as (
    select *, avg(card_holders) over () as avg_cards_per_bucket from bucket
)
select age_bracket, customers, card_holders, round(avg_cards_per_bucket, 2) as avg_cards_per_bucket
from with_avg
where card_holders < avg_cards_per_bucket;

-- O21. Rank the Locations as per the number of people who have churned the bank and average balance of the customers.

with loc as (
    select g.geographylocation,
           count(*) as customers,
           sum(b.exited) as churned_customers,
           round(avg(b.balance), 2) as avg_balance
    from customer_info c
    join bank_churn b on b.customerid = c.customerid
    join geography g on g.geographyid = c.geographyid
    group by g.geographylocation
)
select geographylocation,
       customers, churned_customers,
  round(100.0 * churned_customers / customers, 2) as churn_rate_pct,
       avg_balance,
       dense_rank() over (order by churned_customers desc) as churn_rank,
 dense_rank() over (order by avg_balance desc) as balance_rank
from loc
order by churn_rank, balance_rank;


-- O22.	As we can see that the “CustomerInfo” table has the CustomerID and Surname, 
-- now if we have to join it with a table where the primary key is also a combination of 
-- CustomerID and Surname, come up with a column where the format is “CustomerID_Surname”.

select concat(CustomerId,'_',surname) as customerID_surname from customer_info;

-- O23.	Without using “Join”, can we get the “ExitCategory” from ExitCustomers table to Bank_Churn table? If yes do this using SQL.

select b.customerid, b.exited, (select e.exitcategory from exit_customer e
        where e.exitid = b.exited) as exitcategory
from bank_churn b;

-- O25.	Write the query to get the customer IDs, their last name, and whether they are active or not for 
-- the customers whose surname ends with “on”.

select c.customerid, c.surname, a.activecategory as raw_status,
       case when b.exited = 1 then 'Inactive member'
            else a.activecategory end as corrected_status
from customer_info c
join bank_churn b on b.customerid = c.customerid
join active_customer a on a.activeid   = b.isactivemember
where c.surname like '%on'
order by c.customerid;

-- O26.	Can you observe any data disrupency in the Customer’s data? As a hint it’s present in the IsActiveMember and Exited columns.
-- One more point to consider is that the data in the Exited Column is absolutely correct and accurate.

select exited, isactivemember, count(*) as customers from bank_churn
group by exited, isactivemember
order by exited, isactivemember;


-- Subjective Questions -- 

-- Created a view so that follow-up queries run more efficiently.

create or replace view  customer_360 as (
select c.customerid, c.surname, c.age,
  case when c.age between 18 and 30 then '18-30'
     when c.age > 30 and c.age < 50 then '30-50'
     else '50+' end as age_bracket,
        g.gendercategory as gender,
          geo.geographylocation as geography,
        c.estimatedsalary, c.bankdoj, year(c.bankdoj) as join_year,
       b.creditscore,
       case when b.creditscore >= 750 then 'great (750+)'
          when b.creditscore >= 650 then 'good (650-749)'
         when b.creditscore >= 450 then 'average (450-649)'
            else 'below average (<450)' end as credit_segment,
       b.tenure,
       case when b.tenure <= 4 then '1 new (3-4 yrs)'
        when b.tenure = 5  then '2 mid (5 yrs)'
            else '3 long-term (6-7 yrs)' end as tenure_segment,
       b.balance,
       case when b.balance = 0  then '0 zero'
		when b.balance < 100000 then '1 under 100k'
	when b.balance < 140000 then '2 100k-140k'
		else '3 140k+' end as balance_tier,
       b.numofproducts,
       case when b.numofproducts = 1 then '1 product'
          when b.numofproducts = 2 then '2 products'
            else '3-4 products' end  as product_tier,
       b.hascrcard,
       case when b.exited = 1 then 0 else b.isactivemember end as is_active_clean,
       b.isactivemember as is_active_raw,
       b.exited
from customer_info c
join bank_churn b  on b.customerid = c.customerid
join gender g on g.genderid   = c.genderid
join geography geo on geo.geographyid = c.geographyid);


-- S1. Customer Behavior Analysis: What patterns can be observed in the spending habits 
-- of long-term customers compared to new customers, and what might these patterns suggest about customer loyalty?

select tenure_segment,
count(*) as customers,
round(avg(balance), 0) as avg_balance,
 round(100.0 * avg(balance = 0), 1) as pct_zero_balance,
round(avg(numofproducts), 2)  as avg_products,
round(avg(estimatedsalary), 0)  as avg_salary,
round(100.0 * avg(hascrcard), 1) as pct_card_holder,
round(100.0 * avg(is_active_clean), 1)  as pct_active_corrected,
round(100.0 * avg(exited), 2)  as churn_pct
from customer_360
group by tenure_segment
order by tenure_segment;

-- S2.	Product Affinity Study: Which bank products or 
-- services are most commonly used together, and how might this influence cross-selling strategies?

select
    case when hascrcard = 1 then 'card holder' else 'no card' end as card_status,
    numofproducts,
    count(*) as customers,
    round(100.0 * count(*) / sum(count(*)) over (), 1) as pct_of_all,
    round(100.0 * avg(exited), 1) as churn_pct,
    round(avg(balance), 0) as avg_balance
from bank_churn
group by card_status, numofproducts
order by card_status, numofproducts;




-- S3. Geographic Market Trends: How do economic indicators in different 
-- geographic regions correlate with the number of active accounts and customer churn rates?
select
    geography, count(*) as customers,
    sum(case when is_active_clean = 1 then 1 else 0 end) as active_accounts,
    round(100.0 * avg(is_active_clean), 1) as active_pct,
    sum(exited) as churned,
    round(100.0 * avg(exited), 1) as churn_pct
from customer_360
group by geography
order by churn_pct desc;

-- S4.	Risk Management Assessment: Based on customer profiles, 
-- which demographic segments appear to pose the highest financial risk to the bank, and why?

with seg as (
select age_bracket, geography, gender,
       count(*) as customers, sum(exited) as churned,
    round(100.0 * avg(exited), 1) as churn_pct,
   round(sum(case when exited = 1 then balance else 0 end), 0) as balance_lost
    from customer_360
    group by age_bracket, geography, gender
)
select age_bracket, geography, gender, customers, churned, churn_pct, balance_lost,
round(100.0 * balance_lost / sum(balance_lost) over (), 1) as pct_of_balance_lost,
  round(churn_pct / (100.0 * sum(churned) over () / sum(customers) over ()), 2) as risk_lift,
       rank() over (order by balance_lost desc) as loss_rank
from seg
order by loss_rank;

-- S5. Customer Tenure Value Forecast: How would you use the available 
-- data to model and predict the lifetime (tenure) value in the bank of different customer segments?
select
    age_bracket, count(*) as customers,  round(avg(tenure), 2) as avg_tenure,
round(avg(balance), 0) as avg_balance, round(100.0 * avg(exited), 1) as churn_pct,
    round(avg(tenure) * (1 - avg(exited)), 2) as expected_tenure_proxy,
    round(avg(balance) * avg(tenure) * (1 - avg(exited)), 0) as expected_value_proxy
from customer_360
group by age_bracket
order by expected_value_proxy desc;

-- S6.	Marketing Campaign Effectiveness: How could you assess the impact of marketing campaigns on customer retention
--  and acquisition within the dataset? What extra information would you need to solve this?
select age_bracket, geography,
    count(*) as customers,
    round(100.0 * avg(1 - exited), 1) as retention_pct
from customer_360
group by age_bracket, geography
order by retention_pct asc;


-- s7. Customer Exit Reasons Exploration: Can you identify common characteristics or trends 
-- among customers who have exited that could explain their reasons for leaving?

-- (a) profile of leavers vs stayers

select case when exited = 1 then 'exited' else 'retained' end as grp,
       count(*)  as customers,
       round(avg(age), 1) as avg_age,
       round(avg(creditscore), 0)  as avg_credit_score,
       round(avg(tenure), 2)  as avg_tenure,
       round(avg(balance), 0) as avg_balance,
       round(avg(estimatedsalary), 0) as avg_salary,
       round(avg(numofproducts), 2)  as avg_products,
       round(100.0 * avg(gender = 'Female'), 1)  as pct_female,
       round(100.0 * avg(geography = 'Germany'), 1) as pct_germany,
       round(100.0 * avg(balance = 0), 1) as pct_zero_balance,
       round(100.0 * avg(hascrcard), 1) as pct_card_holder
from customer_360
group by exited;

-- (b) churn rate by attribute, ranked by lift (1.00 = bank average of 20.37%)
-- overall churn rate (for lift)
select 'age_bracket' as attr, age_bracket as value_,
       count(*) as customers, sum(exited) as churned,
       round(100.0*avg(exited),1) as churn_pct,
       round(avg(exited)/(select avg(exited) from customer_360),2) as lift
from customer_360 group by age_bracket

union all
select 'geography', geography,
       count(*), sum(exited),
       round(100.0*avg(exited),1),
       round(avg(exited)/(select avg(exited) from customer_360),2)
from customer_360 group by geography

union all
select 'gender', gender,
       count(*), sum(exited),
       round(100.0*avg(exited),1),
       round(avg(exited)/(select avg(exited) from customer_360),2)
from customer_360 group by gender

union all
select 'product_tier', product_tier,
       count(*), sum(exited),
       round(100.0*avg(exited),1),
       round(avg(exited)/(select avg(exited) from customer_360),2)
from customer_360 group by product_tier

union all
select 'balance_tier', balance_tier,
       count(*), sum(exited),
       round(100.0*avg(exited),1),
       round(avg(exited)/(select avg(exited) from customer_360),2)
from customer_360 group by balance_tier

union all
select 'credit_segment', credit_segment,
       count(*), sum(exited),
       round(100.0*avg(exited),1),
       round(avg(exited)/(select avg(exited) from customer_360),2)
from customer_360 group by credit_segment

union all
select 'tenure_segment', tenure_segment,
       count(*), sum(exited),
       round(100.0*avg(exited),1),
       round(avg(exited)/(select avg(exited) from customer_360),2)
from customer_360 group by tenure_segment

union all
select 'has_card',
       case when hascrcard = 1 then 'card'
            when hascrcard = 0 then 'no card'
            else 'unknown' end,
       count(*), sum(exited),
       round(100.0*avg(exited),1),
       round(avg(exited)/(select avg(exited) from customer_360),2)
from customer_360
group by case when hascrcard = 1 then 'card'
              when hascrcard = 0 then 'no card'
              else 'unknown' end

order by lift desc;

-- s8.	Are 'Tenure', 'NumOfProducts', 'IsActiveMember', and 'EstimatedSalary' important for predicting if a customer will leave the bank?
select 'tenure' as variable, tenure_segment as band,
       count(*) as customers, round(100.0 * avg(exited), 1) as churn_pct
from customer_360 group by tenure_segment

union all
select 'numofproducts', product_tier,
       count(*), round(100.0 * avg(exited), 1)
from customer_360 group by product_tier

union all
select 'isactivemember', case when is_active_clean = 1 then 'active' else 'inactive' end,
       count(*), round(100.0 * avg(exited), 1)
from customer_360
group by case when is_active_clean = 1 then 'active' else 'inactive' end

union all
select 'estimatedsalary',
       case when estimatedsalary < 50000 then 'under 50k'
            when estimatedsalary < 100000 then '50k-100k'
            when estimatedsalary < 150000 then '100k-150k'
            else '150k+' end,
       count(*), round(100.0 * avg(exited), 1)
from customer_360
group by case when estimatedsalary < 50000 then 'under 50k'
              when estimatedsalary < 100000 then '50k-100k'
              when estimatedsalary < 150000 then '100k-150k'
              else '150k+' end
order by variable, churn_pct desc;

-- S9.	Utilize SQL queries to segment customers based on demographics and account details.

-- (a) demographic segments: age x country x gender 

select age_bracket, geography, gender, count(*)  as customers,
       round(avg(balance), 0)  as avg_balance,
       round(avg(estimatedsalary), 0) as avg_salary,
       round(avg(creditscore), 0) as avg_credit_score,
       round(100.0 * avg(exited), 1) as churn_pct
from customer_360
group by age_bracket, geography, gender
order by age_bracket, geography, gender;

-- (b) account segments: balance tier x product tier
select balance_tier, product_tier, count(*)  as customers,
       round(100.0 * avg(exited), 1)  as churn_pct,
       round(100.0 * avg(is_active_clean), 1) as pct_active_corrected
from customer_360
group by balance_tier, product_tier
order by balance_tier, product_tier;

-- S10.	How can we create a conditional formatting setup to visually highlight
-- customers at risk of churn and to evaluate the impact of credit card rewards on customer retention?

select customerid, surname, geography, age_bracket, balance_tier,
       is_active_raw, numofproducts, hascrcard,
       case when is_active_raw = 0 and balance >= 100000 and numofproducts = 1
            then 'at risk' else 'not at risk' end as risk_flag
from customer_360
where exited = 0
order by risk_flag asc, balance desc;



-- S11. What is the current churn rate per year and overall as well in the bank? Can you suggest some 
-- insights to the bank about which kind of customers are more likely to churn and what different strategies 
-- can be used to decrease the churn rate?

select cast(join_year as char) as join_year, count(*)  as customers, sum(exited) as churned,
       round(100.0 * avg(exited), 2) as churn_pct
from customer_360
group by join_year
union all
select 'overall', count(*), sum(exited), round(100.0 * avg(exited), 2)
from customer_360
order by join_year;


-- S14.	In the “Bank_Churn” table how can you modify the name of the “HasCrCard” column to “Has_creditcard”?

alter table bank_churn rename column hascrcard  to Has_creditcard;




select age_bracket, min(age) as min_age, max(age) as max_age, count(*) as customers
from customer_360
group by age_bracket
order by min_age;