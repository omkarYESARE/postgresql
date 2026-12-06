/*
Question: What skills are required for the top-paying data analyst jobs?
Use the top 10 highest-paying Data Analyst jobs from first query   
Add the specific skills required for these roles 
Why? It provides a detailed look at which high-paying jobs demand certain skills,
 helping job seekers understand which skills to develop that align with top salaries

*/

WITH top_paying_jobs AS(
    SELECT
        job_id,
        job_title,
        job_posted_date,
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
    LIMIT 10
)

SELECT
    jobs.*,
    skills
FROM
    top_paying_jobs jobs
INNER JOIN skills_job_dim skill_id
ON jobs.job_id=skill_id.job_id
INNER JOIN skills_dim skill
ON skill_id.skill_id=skill.skill_id
-- GROUP BY
--     skills,
--     jobs.job_id,
--     jobs.job_title,
--     jobs.job_posted_date,
--     jobs.salary_year_avg,
--     jobs.company_name
LIMIT 10