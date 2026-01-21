drop function if exists check_null;
create or replace function check_null(t_name text)
returns table(col_name text, num_null bigint)
as $$
declare 
	col text;
	num bigint;
begin
	for col in
		select column_name
		from information_schema."columns"
		where table_name=t_name
		order by ordinal_position
	loop
		execute format(
			'select count(*) from %I where %I is null',
			t_name,
			col
		) into num;
		col_name := col;
		num_null := num;
		return next;
	end loop;
end;
$$ language plpgsql;


select * from check_null('accounts');

select * from check_null('subscriptions');

select * from check_null('feature_usage');

select * from check_null('churn_events');

select * from check_null('support_tickets');
