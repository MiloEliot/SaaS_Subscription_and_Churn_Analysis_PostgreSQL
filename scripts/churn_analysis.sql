


-- the total amount of refund for churn events with different reasons
select reason_code, sum(refund_amount_usd) as total_refund
from churn_events 
group by reason_code 
order by total_refund desc;


-- satisfaction score vs churn flag
select a.churn_flag, 
       round(avg(st.satisfaction_score),3) as mean_satisfaction_score
from support_tickets st 
join accounts a on st.account_id =a.account_id 
group by a.churn_flag;

-- resolution time vs churn flag
select a.churn_flag, 
       round(avg(st.resolution_time_hours), 3) as mean_resolution_hours
from support_tickets st 
join accounts a on st.account_id =a.account_id 
group by a.churn_flag;


-- first response time vs churn flag
select a.churn_flag, 
       round(avg(st.first_response_time_minutes), 3) as mean_first_response_minutes
from support_tickets st 
join accounts a on st.account_id =a.account_id 
group by a.churn_flag;

-- the number of different reasons for churn events
select reason_code, count(reason_code)
from churn_events
group by reason_code
order by count desc;

-- view 1
drop view if exists join_feature_subscription_account;
create or replace view join_feature_subscription_account as (
	select 
		fu.usage_id,
		fu.subscription_id,
		fu.usage_date,
		fu.feature_name,
		fu.usage_count,
		fu.usage_duration_secs,
		fu.error_count,
		fu.is_beta_feature,
		s.account_id,
		s.start_date,
		s.end_date,
		s.plan_tier,
		s.seats,
		s.mrr_amount,
		s.arr_amount,
		s.is_trial,
		s.upgrade_flag,
		s.downgrade_flag,
		s.churn_flag,
		s.billing_frequency,
		s.auto_renew_flag,
		a.account_name,
		a.industry,
		a.country
	from feature_usage fu 
	join subscriptions s on fu.subscription_id = s.subscription_id  
	join accounts a on a.account_id = s.account_id
);

-- top features used by customers who chose to cancel the plan; ordered by usage count
select feature_name, sum(usage_count) as total_usage_count
from join_feature_subscription_account
where churn_flag = true
group by feature_name
order by total_usage_count desc
limit 5;

-- top features used by customers who chose to cancel the plan; ordered by usage duration
select feature_name, sum(usage_duration_secs) as total_usage_secs
from join_feature_subscription_account
where churn_flag=true
group by feature_name
order by total_usage_secs desc
limit 5;

-- top features used by customers who chose to cancel the plan ordered; by error count
select feature_name, sum(error_count) as total_error_count
from join_feature_subscription_account
where churn_flag=true 
group by feature_name 
order by total_error_count desc
limit 10;









