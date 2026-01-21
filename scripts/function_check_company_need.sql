drop function if exists check_company_need(varchar(32));
create or replace function check_company_need(company varchar(32))
returns table (
	account_id id_type,
	account_name varchar(32),
	subscription_id id_type,
	churn_flag boolean,
	feature_name varchar(16),
	total_usage_count bigint,
	total_usage_duration_secs bigint
)
as $$
begin
	return query
	select a.account_id, 
	       a.account_name, 
	   	   s.subscription_id, 
	       s.churn_flag, 
	       fu.feature_name, 
	       sum(fu.usage_count) over(partition by fu.feature_name, s.subscription_id) as total_usage_count,
	       sum(fu.usage_duration_secs) over(partition by fu.feature_name, s.subscription_id) as total_usage_duration_secs
	from accounts a
	join subscriptions s on a.account_id=s.account_id
	join feature_usage fu on fu.subscription_id=s.subscription_id
	where a.account_name=company;
end;
$$ language plpgsql;


select * from check_company_need('Company_0');






