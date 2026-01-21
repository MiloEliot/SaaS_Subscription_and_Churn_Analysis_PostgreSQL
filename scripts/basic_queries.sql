-- The number of accounts opened in different countries
select country, count(country)
from accounts
group by country
order by count desc;


-- The number of plans chosen by customers
select plan_tier, count(plan_tier)
from accounts
group by plan_tier
order by count desc;


-- The number of opened accounts vs referral source
select referral_source, count(referral_source)
from accounts
group by referral_source
order by count desc;

-- The number of different plans partition by source of referral
select plan_tier, referral_source, count(plan_tier)
from accounts
group by plan_tier, referral_source
order by plan_tier, count desc;


-- The number of different plans partition by industry
select plan_tier, industry, count(plan_tier)
from accounts
group by plan_tier, industry
order by plan_tier, count desc;

-- the number of churn flag in different plan tier
select plan_tier, count(plan_tier)
from accounts
where churn_flag = true
group by plan_tier;


-- number of seats vs subscription plan 
select plan_tier, round(avg(seats),3) as mean_seats, round(percentile_cont(0.5) within group (order by seats)) as median_seats
from accounts
group by plan_tier;


-- escalation flag vs resolution time
select escalation_flag, avg(resolution_time_hours) as mean_resolution_hours
from support_tickets st 
group by escalation_flag;


-- reactivation vs churn reason
select reason_code, total_reactivation/total_event::numeric as reactivation_rate
from(
	select reason_code, sum(is_reactivation::int) as total_reactivation, count(reason_code) as total_event
	from churn_events 
	group by reason_code
) stat
order by reactivation_rate;

