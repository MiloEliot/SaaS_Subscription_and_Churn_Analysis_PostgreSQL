-- Feature adpotion 

-- which features are most commonly used? 
 select feature_name, sum(usage_count) as total_usage_count
 from feature_usage 
 group by feature_name 
 order by total_usage_count desc;

-- which features are used for the longest time? 
 select feature_name, sum(usage_duration_secs) as total_usage_time
 from feature_usage 
 group by feature_name 
 order by total_usage_time desc;

-- Top 3 features used by different industry
drop view if exists feature_usage_analysis;
create or replace view feature_usage_analysis as (
	select 
		a.industry, 
		fu.feature_name, 
		sum(fu.usage_count) as total_usage, 
		sum(fu.usage_duration_secs) as total_usage_duration
	from feature_usage fu 
	left join subscriptions s on fu.subscription_id = s.subscription_id 
	left join accounts a on s.account_id = a.account_id
	group by a.industry, fu.feature_name
);

with cte as (
	select 
		industry,
		feature_name,
		rank() over(partition by industry order by total_usage desc) as rank_usage_count
	from feature_usage_analysis
) 
select * 
from cte 
where rank_usage_count <= 3;

with cte as (
	select 
		industry,
		feature_name,
		rank() over(partition by industry order by total_usage_duration desc) as rank_usage_duration
	from feature_usage_analysis
) 
select * 
from cte 
where rank_usage_duration <= 3;
