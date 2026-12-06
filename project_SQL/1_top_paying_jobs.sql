/* 
Question: What are the top-paying data analyst jobs?  
Identify the top 10 highest-paying Data Analyst roles that are available remotely.
Focuses on job postings with specified salaries (remove nulls).
Why? Highlight the top-paying opportunities for Data Analysts, offering insights into employment opportunities
*/

SELECT
    job_id,
    job_title,
    job_posted_date,
    job_location,
    job_schedule_type,
    salary_year_avg,
    name company_name
FROM
    job_postings_fact jp_facts
LEFT JOIN company_dim company_info
ON jp_facts.company_id=company_info.company_id
WHERE
    job_title_short='Data Analyst'
    AND salary_year_avg IS NOT NULL
    AND job_location='India'
ORDER BY
    salary_year_avg DESC
LIMIT 10;