/*
Question: What are the top skills based on salary?
Look at the average salary associated with each skill for Data Analyst positions   
Focuses on roles with specified salaries, regardless of location
Why? It reveals how different skills impact salary levels for Data Analysts 
and helps identify the most financially rewarding skills to acquire or
improve   
*/

SELECT
    skills,
    round(avg(salary_year_avg),0) avg_salary   
FROM 
    job_postings_fact jobs
INNER JOIN skills_job_dim skill_id ON jobs.job_id = skill_id.job_id
INNER JOIN skills_dim skill ON skill_id.skill_id = skill.skill_id
WHERE
    job_title_short='Data Analyst'
    AND salary_year_avg IS NOT NULL
GROUP BY
    skill.skills
ORDER BY
    avg_salary DESC
LIMIT 5