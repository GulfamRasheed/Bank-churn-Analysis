--check null values
select *
from churn
where customerid is null

--check duplicates
select customerid
from churn
group by customerid 
having count(customerid)>1;


--churn_rate
select 
      count(*) as total_customer,
      sum(case when exited=1 then 1 else 0 end) as churn_customer,
      round(100.0*sum(case when exited=1 then 1 else 0 end )/count(*),2) as churn_rate
from churn; 

--churn_rate geography
select 
      geography,
      count(*) as total_customer,
      sum(case when exited=1 then 1 else 0 end) as churn_customer,
      round(100.0*sum(case when exited=1 then 1 else 0 end )/count(*),2) as churn_rate
from churn 
group by geography
order by churn_rate desc;

--age wise churn_rate
select 
      case 
      when age <30 then '18-29'
      when age between 30 and 40 then '30_40'
      when age between 41 and 50 then '41-50'
      when age between 51 and 60 then '51_60'
      else '60+'
      end as age_group,
      count(*) as total_customer,
      sum(case when exited=1 then 1 else 0 end ) as churn_customer,
      round(100.0*sum(case when exited=1 then 1 else 0 end )/count(*),2) as churn_rate
from churn 
group by age_group
order by age_group

--customer_status
select 
   case when isactivemember=1 then 'Active'else 'inactive' end as customer_status,
   count(*) as total_customer,
   sum(case when exited=1 then 1 else 0 end ) as churned,
   round(100.0*sum(case when exited=1 then 1 else 0 end )/count(*),2) as churn_rate
from churn
group by isactivemember

--no of products vs churn
select 
    numofproducts,
    count(*) as total_customer,
    sum(case when exited=1 then 1 else 0 end ) as churn_customer,
    round(100.0*sum(case when exited=1 then 1 else 0 end )/count(*),2) as churn_rate
 from churn 
 group by numofproducts   
 order by numofproducts

--credit score 
select
      case 
          when creditscore<500 then  'poor'
          when creditscore between 500 and 600 then 'fair'
          when creditscore between 601 and 700 then 'good'
          else 'better'
          end as credit_band,
          count(*) as total_customer,
          sum(case when exited=1 then 1 else 0 end ) as churned_customer,
          round(100.0*sum(case when exited=1 then 1 else 0 end)/count(*),2) as churn_rate
from churn
group by credit_band
order by credit_band

-- tenure vs churn
select 
      case
      when tenure <=1 then 'bad'
      when tenure between 2 and 5 then 'average'
      when tenure between 6 and 8 then 'good' 
      else 'best' end  as band,
      count(*) as total_customer,
      sum(case when exited=1 then 1 else 0 end ) as churned_customer,
      round(100.0*sum(case when exited=1 then 1 else 0 end)/count(*),2) as churn_rate
from churn
group by band 
order by band desc 


select
      tenure,
    count(*) as total_customer,
      sum(case when exited=1 then 1 else 0 end ) as churned_customer,
      round(100.0*sum(case when exited=1 then 1 else 0 end)/count(*),2) as churn_rate
from churn
group by tenure


select 
    geography,
    isactivemember,
    numofproducts,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN exited = 1 THEN 1 ELSE 0 END) AS churned,
    ROUND(100.0 * SUM(CASE WHEN exited = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate
FROM churn
GROUP BY geography, isactivemember, numofproducts



