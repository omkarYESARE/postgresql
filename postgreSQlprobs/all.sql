select job_title as JOB_Name,
    job_location Location,
    -- if we want to extract only some part of the 
    -- col which consist date with time and we only want
    -- a specific thing we use :: as below    
    job_posted_date::time date
FROM job_postings_fact
LIMIT 10;
-- TIME ZONE CONVERSION
select job_title as JOB_Name,
    job_location Location,
    -- we used 'at time zone' 2 times cause we dont have time 
    -- zone for the given data
    -- the 1st 'at time zone' is used to specify the time zone
    -- we collected data from 
    -- 2nd for to which we want to convert it to...
    job_posted_date::time at time zone 'UTC' at time zone 'IST' date
FROM job_postings_fact
LIMIT 10;
--if u want to apply distinct only on one col we can use--
select DISTINCT on(job_location) --   job_title as JOB_Name,
    job_location Location,
    job_posted_date::time date
FROM job_postings_fact
ORDER BY job_location,
    job_posted_date
LIMIT 10;
--using extract
select DISTINCT on (job_location) job_title as JOB_Name,
    job_location Location,
    -- if we want to extract only some part of the 
    -- col which consist date with time and we only want
    -- a specific thing we use :: as below    
    job_posted_date::time date,
    extract (
        month
        from job_posted_date
    ) MONTHs
FROM job_postings_fact
ORDER BY job_location DESC
LIMIT 10;
-- Write a query to find the average salary both yearly (salary_year_avg) and hourly (salary_hour_avg) for job postings that were posted after June 1, 2023. Group the results by job schedule type--
SELECT avg(salary_year_avg) avg_salary_yearly,
    avg(salary_hour_avg) avg_hour_salary
FROM job_postings_fact
WHERE job_posted_date > '2023-6-1'
GROUP BY job_schedule_type;
--Write a query to count the number of job postings for each month in 2023, adjusting the job_posted_date to be in 'America/New_York' time zone before extracting (hint) the month. Assume the job_posted_date is stored in UTC. Group by and order by the month.
SELECT count(job_posted_date) no_of_jobs,
    EXTRACT(
        month
        from job_posted_date at time zone 'UTC' at time zone 'America/New_York'
    ) months
FROM job_postings_fact
GROUP BY months
ORDER BY months;
--Write a query to find companies (include company name) that have posted jobs offering health insurance, where these postings were made in the second quarter of 2023. Use date extraction to filter by quarter
SELECT name
FROM job_postings_fact
    LEFT JOIN company_dim on job_postings_fact.company_id = company_dim.company_id
WHERE EXTRACT(
        quarter
        from job_posted_date
    ) = 2
    and job_health_insurance = TRUE
 --create there tables as jan,feb,march consting of only data of there respective month
    --JAN table
    create table jan_jobs as
select *
from job_postings_fact
where extract(
        month
        from job_posted_date
    ) = 1;
--FEB table
create table feb_jobs as
select *
from job_postings_fact
where extract(
        month
        from job_posted_date
    ) = 2;
--MAr table
create table mar_jobs as
select *
from job_postings_fact
where extract(
        month
        from job_posted_date
    ) = 3;
--LOOPS 
--CASE loop(same as if)
--eg 1
select count(job_id) as no_of_jobs,
    job_location,
    job_title,
    case
        when job_location = 'Anywhere' then 'remote'
        when job_location = 'India' then 'local'
        else 'onsite'
    end as job_catagory
FROM job_postings_fact
GROUP BY job_catagory;
--eg 2
select count(job_id) as no_of_jobs,
    job_location,
    job_title,
    case
        when job_location = 'Anywhere' then 'remote'
        when job_location = 'India' then 'local'
        else 'onsite'
    end as job_catagory
FROM job_postings_fact
GROUP BY job_catagory;
/*"I want to categorize the salaries from each job posting. To see if it fits in my desired salary range."
 
 Bucket salaries: Group salaries into distinct categories/buckets.
 Define custom thresholds: Set your own conditions for what counts as a high, standard, or low salary.
 Purpose (bucketing): Makes it easier to spot which job postings are worth checking out based on pay—a standard data analysis technique for reviewing categories.
 Role filter: Focus only on data analyst roles.
 Sorting: Order the results from highest to lowest*/
select job_title,
    CASE
        when salary_year_avg between 15000 and 30000 then 'low'
        when salary_year_avg between 30000 and 70000 then 'standard'
        when salary_year_avg > 70000 then 'high'
        else 'dont_do'
    end as salary
from job_postings_fact
where job_title like '%Data_Analyst%'
ORDER BY salary DESC;
/*
 ==============USING SUB_QUERES===================================
 find the company names which does not require job degree to join
 */
select name,
    company_id
from company_dim
where company_id in(
        select company_id
        from job_postings_fact
        where job_no_degree_mention = true
    );
/*
 Identify the top 5 skills that are most frequently mentioned in job postings. Use a subquery to find the skill IDs with the highest counts in the skills_job_dim table and then join this result with the skills_dim table to get the skill names.
 */
select skills
from skills_dim
where skills_dim.skill_id in(
        select s_id.skill_id
        from skills_job_dim s_id
            left join skills_dim sk on s_id.skill_id = sk.skill_id
        GROUP BY s_id.skill_id
        order BY count(*) desc
        LIMIT 5
    )
    /*Determine the size category ('Small', 'Medium', or 'Large') for each company by first identifying the number of job postings they have. Use a subquery to calculate the total job postings per company. A company is considered 'Small' if it has less than 10 job postings, 'Medium' if the number of job postings is between 10 and 50, and 'Large' if it has more than 50 job postings. Implement a subquery to aggregate job counts per company before classifying them based on size.*/


select company_id,
    total_job,
    name,
    case
        when total_job < 10 then 'Small'
        when total_job between 10 and 50 then 'Medium'
        when total_job > 50 then 'high'
        else 'nothing'
    end as company_catagory
from (
        select 
            jpf.company_id,
            count(jpf.company_id) as total_job,
            name
        from 
            job_postings_fact jpf
            left join company_dim c
            on jpf.company_id=c.company_id
        GROUP BY 
            jpf.company_id,
            c.name
    ) as company_jobs
order BY total_job desc;

/*====================UNION============================*/

select
    job_title_short,
    job_id,
    job_location,
    job_posted_date
from
    jan_jobs
UNION

select
    job_title_short,
    job_id,
    job_location,
    job_posted_date
from
    feb_jobs;

/* Goal: Get the corresponding skill and skill type for each job posting in Q1 (q1).

Inclusion rule: Include job postings without any skills as well.

Business context ("Why"): Look at the skills and skill types for each job in the first quarter that has a salary greater than $70,000 */

with quarter1 as(
    select
        job_id
    from
        job_postings_fact
    where
        extract(quarter from job_posted_date)=1
        and salary_year_avg>70000

)

select
    q1.job_id,
    sk_dim.skill_id,
    skill.skills,
    skill.type
from
    quarter1 q1
left join skills_job_dim sk_dim
on q1.job_id=sk_dim.job_id
left join skills_dim skill
on sk_dim.skill_id=skill.skill_id
GROUP BY
    skill.skills,
    q1.job_id,
    sk_dim.skill_id,
    skill.type