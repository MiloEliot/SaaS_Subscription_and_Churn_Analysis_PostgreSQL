-- Reactivation analysis

-- account level
-- definition: the account churns all paid plans for a while and restarts at a later time 
create or replace view reactivation_analysis as ( 
	select 
		account_id, 
		subscription_id as churned_subscription,
		plan_tier as churned_plan,
		end_date,
		lead(plan_tier) over(partition by account_id order by start_date) as next_plan,
		lead(start_date) over(partition by account_id order by start_date) as next_date
	from subscriptions
	where is_trial=false
);


select * 
from reactivation_analysis
where next_date > end_date;

select PERCENTILE_CONT(0.5) within group (order by (next_date - end_date)) as median_gap_days
from reactivation_analysis
where next_date > end_date;


select round(count(*) filter(where next_date > end_date)/count(*)::numeric, 3) as reactivation_rate
from reactivation_analysis 
where next_date > end_date or next_plan is null;

-- subscription level
-- definition: the user cancels a specific plan and restarts the same paid plan afte the end date
with cte as (
	select 
		ra.account_id, 
		ra.churned_plan, 
		ra.end_date,
		s.start_date as reactivation_plan_date,
		rank() over(partition by ra.account_id, ra.end_date order by s.start_date)
	from reactivation_analysis ra
	left join subscriptions s on ra.account_id = s.account_id 
	where s.start_date > ra.end_date and s.plan_tier = ra.churned_plan 
	order by ra.end_date, reactivation_plan_date
)
select
	account_id,
	churned_plan,
	end_date,
	reactivation_plan_date 
from cte  
where rank=1;


with cte as (
	select 
		ra.account_id, 
		ra.churned_plan, 
		ra.end_date,
		s.plan_tier as next_plan,
		s.start_date as reactivation_plan_date
	from reactivation_analysis ra
	left join subscriptions s on ra.account_id = s.account_id 
	where s.start_date > ra.end_date
	order by ra.end_date, reactivation_plan_date
)
select round(count(*) filter(where next_plan = churned_plan )/count(*)::numeric, 3) as reactivation_same_plan_rate
from cte;
