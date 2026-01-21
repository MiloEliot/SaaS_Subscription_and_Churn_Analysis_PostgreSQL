drop domain if exists id_type cascade;
create domain id_type as text check (value ~ '^[A-Z]-[a-z0-9]{6}$');

drop table if exists accounts cascade;
create table if not exists accounts ( 
	account_id id_type primary key,
	account_name varchar(32),
	industry varchar(32),
	country varchar(4),
	signup_date date, 
	referral_source varchar(16),
	plan_tier varchar(16),
	seats int,
	is_trial boolean,
	churn_flag boolean
);


copy accounts(account_id, account_name, industry, country, signup_date, referral_source, plan_tier, seats, is_trial, churn_flag)
from '/Users/yingliu/Documents/GitHub/SaaS_Subscription_Churn_PostgreSQL/data/ravenstack_accounts.csv'
delimiter ','
csv header;


drop table if exists churn_events cascade;
create table if not exists churn_events ( 
	churn_event_id id_type primary key,
	account_id id_type references accounts(account_id)
		on delete cascade
		on update cascade,
	churn_date date,
	reason_code varchar(32),
	refund_amount_usd money,
	preceding_upgrade_flag boolean,
	preceding_downgrade_flag boolean,
	is_reactivation boolean,
	feedback_text text
);


copy churn_events(churn_event_id, account_id, churn_date, reason_code, refund_amount_usd, preceding_upgrade_flag, preceding_downgrade_flag, is_reactivation, feedback_text)
from '/Users/yingliu/Documents/GitHub/SaaS_Subscription_Churn_PostgreSQL/data/ravenstack_churn_events.csv'
delimiter ','
csv header;


drop table if exists subscriptions cascade;
create table if not exists subscriptions (
	subscription_id id_type primary key,
	account_id id_type references accounts(account_id)
		on delete cascade
		on update cascade,
	start_date date,
	end_date date,
	plan_tier varchar(16),
	seats int,
	mrr_amount money,
	arr_amount money,
	is_trial boolean,
	upgrade_flag boolean,
	downgrade_flag boolean,
	churn_flag boolean,
	billing_frequency varchar(16) check(billing_frequency in ('monthly', 'annual')),
	auto_renew_flag boolean
);


copy subscriptions(subscription_id, account_id, start_date, end_date, plan_tier, seats, mrr_amount, arr_amount, is_trial, upgrade_flag, downgrade_flag, churn_flag, billing_frequency, auto_renew_flag)
from '/Users/yingliu/Documents/GitHub/SaaS_Subscription_Churn_PostgreSQL/data/ravenstack_subscriptions.csv'
delimiter ','
csv header;


drop table if exists feature_usage cascade;
create table if not exists feature_usage ( 
	id bigint generated always as identity primary key,
	usage_id id_type,
	subscription_id id_type references subscriptions(subscription_id)
		on delete cascade
		on update cascade,
	usage_date date,
	feature_name varchar(16),
	usage_count int,
	usage_duration_secs int,
	error_count int,
	is_beta_feature boolean
);


copy feature_usage(usage_id, subscription_id, usage_date, feature_name, usage_count, usage_duration_secs, error_count, is_beta_feature)
from '/Users/yingliu/Documents/GitHub/SaaS_Subscription_Churn_PostgreSQL/data/ravenstack_feature_usage.csv'
delimiter ','
csv header;


drop table if exists support_tickets cascade;
create table if not exists support_tickets ( 
	id bigint generated always as identity primary key,
	ticket_id id_type,
	account_id id_type references accounts(account_id)
		on delete cascade 
		on update cascade,
	submitted_at timestamp,
	closed_at timestamp,
	resolution_time_hours numeric,
	priority varchar(8) check(priority in ('low', 'medium', 'high', 'urgent')),
	first_response_time_minutes int, 
	satisfaction_score numeric,
	escalation_flag boolean
);


copy support_tickets(ticket_id, account_id, submitted_at, closed_at, resolution_time_hours, priority, first_response_time_minutes, satisfaction_score, escalation_flag)
from '/Users/yingliu/Documents/GitHub/SaaS_Subscription_Churn_PostgreSQL/data/ravenstack_support_tickets.csv'
delimiter ','
csv header; 

