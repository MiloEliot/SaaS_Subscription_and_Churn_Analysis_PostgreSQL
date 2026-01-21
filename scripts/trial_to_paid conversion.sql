-- trial-to-paid conversion 
-- A successful conversion is considered to be trial without end_date
select count(*) filter(where is_trial=true) as total_trial, 
	   count(*) filter(where is_trial=true and end_date is null) as "conversion",
	   round(count(*) filter(where is_trial=true and end_date is null)::numeric 
	   / count(*) filter(where is_trial=true), 3) as conversion_rate
from subscriptions;
