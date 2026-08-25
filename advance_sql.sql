select
     customerid,  
     geography,
     balance,
     rank() over (partition by geography order by balance desc) as rank 
     from churn
     limit 10  


select  
    tenure,
    sum(CASE WHEN exited = 1 THEN 1 ELSE 0 END) AS churned_this_tenure,
    sum(sum(CASE WHEN exited = 1 THEN 1 ELSE 0 END)) OVER (ORDER BY tenure)
       AS running_churned_total
from churn 
group BY tenure
order  BY tenure;  


select
     customerid,  
     geography,
     balance,
     dense_rank() over (partition by geography order by balance desc) as rank 
from churn
    
with chunk as (select numofproducts,
      count(*) as total_customer,
     sum( case when exited=1  then 1 else 0 end) as churned_customer,
     round( 100* sum( case when exited=1  then 1 else 0 end)/count(*) ,2) 
     as churn_rate  
from churn
group by numofproducts)
select *,
   round(avg(churn_rate),2) as avg_churn_rate
  from chunk 
group by numofproducts, total_customer, churned_customer, churn_rate;


select
     case 
     when balance=0 then 'Low balance'
     when balance between 0.01 and 100000 then 'medium'
     else 'high' end as balance_band,
     count(*) as total_customer,
     sum(case when exited=1 then 1 else 0 end) as churned_customer,
     round(100*sum(case when exited=1 then 1 else 0 end)/count(*),2) as churn_rate

     from churn
     group by balance_band


with ranked_customers as  (
    select
        customerid, geography,  balance,
        percent_rank() over (partition by geography order by  balance) AS pct_rank
    from churn
)
select
    customerid,  geography, balance, pct_rank*100 as prt
from ranked_customers
where pct_rank >= 0.95
order  BY geography, balance desc
limit 5

