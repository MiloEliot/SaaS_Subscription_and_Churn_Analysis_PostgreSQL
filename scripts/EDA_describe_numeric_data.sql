drop function if exists description_numeric_data(text);
create or replace function description_numeric_data(t_name text)
returns table(
	col_name text,
	min_value numeric,
	first_quantile numeric,
	median_value numeric,
	third_quantile numeric,
	max_value numeric,
	mean_value numeric
)
as $$
declare
	col text;
	min_temp numeric;
	fq_temp numeric;
	median_temp numeric;
	tq_temp numeric;
	max_temp numeric;
	mean_temp numeric;
begin
	for col in
		select column_name
		from information_schema.columns
		where table_name=t_name and (data_type in ('integer', 'money', 'numeric'))
		order by ordinal_position
	loop
		execute format('select min(%I::numeric) from %I', col, t_name) into min_temp;
		execute format('select percentile_cont(0.25) within group(order by %I::numeric) from %I', col, t_name) into fq_temp;
		execute format('select percentile_cont(0.5) within group(order by %I::numeric) from %I', col, t_name) into median_temp;
		execute format('select percentile_cont(0.75) within group(order by %I::numeric) from %I', col, t_name) into tq_temp;
		execute format('select max(%I::numeric) from %I', col, t_name) into max_temp;
		execute format('select avg(%I::numeric) from %I', col, t_name) into mean_temp;

		col_name := col;
		min_value := min_temp;
		first_quantile := fq_temp;
		median_value := median_temp;
		third_quantile := tq_temp;
		max_value := max_temp;
		mean_value := mean_temp;

		return next;
	end loop;
end;
$$ language plpgsql;


select * from description_numeric_data('accounts');

select * from description_numeric_data('subscriptions');

select * from description_numeric_data('churn_events');

select * from description_numeric_data('support_tickets');

select * from description_numeric_data('feature_usage');


