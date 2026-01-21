drop view subscriptions_2023;
create or replace view subscriptions_2023 as (
	select subscription_id,
		   start_date, 
		   account_id,
		   extract(month from start_date) as start_month,
		   end_date, 
		   case
		   	when end_date > '2023-12-31' then null
		   	else extract(month from end_date)
		   end as end_month, 
		   mrr_amount
	from subscriptions
	where is_trial=false and start_date >= '2023-01-01'::date and start_date <= '2023-12-31'::date
);


do $$
declare
	mon int;
	current_earn money;
	current_loss money;
	total_amount money :=0;
begin
	for mon in
		select distinct start_month
		from subscriptions_2023
		order by start_month
	loop
		execute format(
					   'select sum(mrr_amount)
						from subscriptions_2023 
						where start_month=%L and end_month is null
						group by start_month', 
						mon) into current_earn;
		execute format(
					   'with months as (
							select generate_series(1,12) as month
						)
						select coalesce(sum(s.mrr_amount), 0::money)
						from months m 
						left join subscriptions_2023 s on m.month=s.end_month
						where m.month=%L
						group by m.month', 
						mon) into current_loss;
		total_amount = total_amount + current_earn - current_loss;
		raise notice 'monthly revenue %: %', mon, total_amount;
	end loop;
end;
$$ ;


create extension if not exists plpython3u;
create or replace function plot_revenue_2023()
returns void
language plpython3u
as $$
	import pandas as pd
	import matplotlib.pyplot as plt
	query_1 = """select start_month, sum(mrr_amount::numeric)::float8 as current_amount
			   from subscriptions_2023
			   group by start_month
			   order by start_month"""
	result1 = plpy.execute(query_1)
	df1 = pd.DataFrame([dict(row) for row in result1])
	temp_ls = list()
	for i in range(df1.shape[0]):
		temp_ls.append(df1.iloc[:i+1, 1].sum())
	df1['current_amount'] = temp_ls

	query_2 = """select end_month, sum(mrr_amount::numeric)::float8 as current_loss
			   from subscriptions_2023
			   where end_month is not null
			   group by end_month
			   order by end_month"""
	result2 = plpy.execute(query_2)
	df2 = pd.DataFrame([dict(row) for row in result2])
	
	df = pd.merge(df1, df2, how='left', left_on='start_month', right_on='end_month').drop(columns='end_month').fillna(0)
	df['revenue'] = df['current_amount'] - df['current_loss']
	
	fig, ax = plt.subplots(figsize=(8,6))
	df.plot(x='start_month', y='revenue', kind='bar', ax=ax)
	ax.plot(df['start_month']-1, df['revenue'], color='black', marker='o', linewidth=2)
	ax.set_xlabel('Month')
	ax.set_ylabel('Revenue')
	ax.set_title('The Monthly Revenue of RavenStack in 2023')
	ax.set_yscale('log') 
	ax.set_ylim(0, 1500000)
	plt.tight_layout()
	plt.savefig('/Users/yingliu/Documents/GitHub/SaaS_Subscription_Churn_PostgreSQL/Revenue_2023.png', dpi=300)
$$;

select * from plot_revenue_2023();




