# Analysis of RavenStack Subscription and Churn 

RavenStack is a fictional platform. Its usage data is simulated and can be used to practice the analysis of the real-world SaaS business. In this project, PostgreSQL and Python are used to analyse the datast and answer relevent questions on the business development. 

The relational database is built with the following [script](./scripts/saas_schema.sql). The schema of the data base is shown below:
![figure 1](./output/saas_schema_dagram.png)

### Q1: Exploratory data analysis
These scripts are used to check if any column in the table [contains null value](./scripts/EDA_check_null.sql) and [describe the distribution of the numeric column](./scripts/EDA_describe_numeric_data.sql).

Usage examples:

```
select * from check_null('accounts');
select * from description_numeric_data('accounts');
```


### Q2: Explore the data with basic SQL queries
A series [basic SQL queries](./scripts/basic_queries.sql) are written to explore the dataset. 

One example is to check the number of accounts opened due to different referral sources. 

```
select referral_source, count(referral_source)
from accounts
group by referral_source
order by count desc;
```
Output: 

|referral_source | count |
|----------------|-------|
| organic        | 114   |
| other          | 103   |
| ads            | 98    |
| events         | 96    |
| partner        | 89    |

Several other relationships are also investigated. For the detail, please refer to the script.


### Q3: The feature adoption
[Script](./scripts/feature_adoption_analysis.sql)

In this part, the feature adoption by customers is analyzed. We can see that **feature 32** is the most popular one by usage count, whereas **feature 24** is the one used for the longest time. The top features used by each industry are investigated as well. Here is the [result](./output/feature_adoption_industry.xlsx).

A function `check_company_need` is also written to check the feature used by a specific company ([script](./scripts/function_check_company_need.sql)).

The usage example: 
```
select * from check_company_need('Company_0');
```
Output to the query: [file](./output/features_used_by_company0.csv)


### Q4: What factors drive the customers to churn? 
The possible factors affect the customers' decision on unsubscribing a plan are studied. With the code snippet below, the contribution of satisfication score, resolution time of an error, and the first response time of an error to unsubscription is analyzed and they do not appear to be decisive. 

```
-- satisfaction score vs churn flag
select a.churn_flag, 
       round(avg(st.satisfaction_score),3) as mean_satisfaction_score
from support_tickets st 
join accounts a on st.account_id =a.account_id 
group by a.churn_flag;

-- resolution time vs churn flag
select a.churn_flag, 
       round(avg(st.resolution_time_hours), 3) as mean_resolution_hours
from support_tickets st 
join accounts a on st.account_id =a.account_id 
group by a.churn_flag;


-- first response time vs churn flag
select a.churn_flag, 
       round(avg(st.first_response_time_minutes), 3) as mean_first_response_minutes
from support_tickets st 
join accounts a on st.account_id =a.account_id 
group by a.churn_flag;
```

Outputs: 

| churn_flag | mean_satisfication_score |
|------------|--------------------------|
| FALSE      | 3.973                    |
| TRUE       | 4.012                    |

| churn_flag | mean_resolution_hours    |
|------------|--------------------------|
| FALSE      | 35.916                   |
| TRUE       | 35.662                   |

| churn_flag | mean_first_response_minutes |
|------------|-----------------------------|
| FALSE      | 89.499                      |
| TRUE       | 84.78                       |

When analyzing the reasons given by the customers, we can see that feature is most important factor why one decided to cancel the plan. 

``` 
-- the number of different reasons for churn events
select reason_code, count(reason_code)
from churn_events
group by reason_code
order by count desc;
```

| reason_code | count |
|-------------|-------|
|   features  |	114   |
|   support	  | 104   |
|   budget    |	104   |
|   unknown	  | 95    |
|  competitor |	92    |
|   pricing	  | 91    |

The specific features potentially leading to cancellation are also investigated. The code can be found in this [script](./scripts/churn_analysis.sql). We can see that **feature 2 and 4** were the mostly used features in terms of both usage count and usage duration by customers who chose to cancel the subscription. Moreover, they have high error counts, which indicates that they probably cannot meet the need of the custormers. 

[output file](./output/feature_analysis_for_cancellation.xlsx)


### Q5: Trial-to-paid conversion
[sript](./scripts/trial_to_paid%20conversion.sql)

```
-- A successful conversion is considered to be a trial without end_date
select count(*) filter(where is_trial=true) as total_trial, 
	   count(*) filter(where is_trial=true and end_date is null) as "conversion",
	   round(count(*) filter(where is_trial=true and end_date is null)::numeric 
	   / count(*) filter(where is_trial=true), 3) as conversion_rate
from subscriptions;
```
| total_trial | conversion | conversion_rate |
|-------------|------------|-----------------|
| 778         | 700        | 0.9             |


### Q6: Plan upgrade analysis 
[script](./scripts/plan_upgrade_analysis.sql)

Output: 
| current_plan | upgrade_to | count |
|--------------|------------|-------|
| Basic	       | Enterprise | 414   |
| Basic	       | Pro        | 396   |
| Pro	       | Enterprise | 425   |

[visualization](./upgrade_visualization/upgrade_analysis.ipynb)

### Q7: Reactivation analysis
The reativation can be defined at two levels:
1. account level: the account churned all paid plans for a while and restarted at a later time 
2. subsciption level: the user cancelled a specific plan and restarted the same paid plan afte the end date

Both cases are studied with the follow [script](./scripts/reactivation_analysis.sql) and the outputs are stored in [reactivation_account_level.csv](./output/reactivation_account_level.csv) and [reactivation_subscription_level.csv](./output/reactivation_subscription_level.csv), respectively. 

For the account level reactivation, the median gap time is 13 days and the reactivation rate is 0.136. The rate for subscrition reactivation is 0.345.

### Q8: Monthly revenue in 2023
The monthly revenue is calculated for all running subscriptions in each month. Specifically, it is composed of three parts: earning from old subscriptions, earning from new subscriptions started in that month, and loss of subscriptions cancelled in that month. 

This [script](./scripts/calculate_monthly_revenue.sql) is used to compute and visualize the monthly revenue. 
![The plot of monthly revenue in 2023](./output/Revenue_2023.png)

