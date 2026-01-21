--The upgrade funnel analysis

with rank_plan as (
	select account_id,
		   subscription_id, 
		   plan_tier,
		   start_date, 
		   rank() over(partition by account_id order by mrr_amount/seats) as plan_level
	from subscriptions 
	where is_trial = false
)
select 
	plan_tier as current_plan,
	next_plan as upgraded_to,
	count(distinct subscription_id)
from (
	select account_id,
		   subscription_id,
		   plan_tier,
		   start_date,
		   plan_level,
		   lead(plan_tier) over(partition by account_id order by start_date) as next_plan,
		   lead(start_date) over(partition by account_id order by start_date) as next_start_date,
		   lead(plan_level) over(partition by account_id order by start_date) as next_level
	from rank_plan
)
where next_level > plan_level
group by current_plan, upgraded_to
order by current_plan;



