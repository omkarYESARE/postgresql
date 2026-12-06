/*
 Question: What are the most in-demand skills for data analysts?
 Join job postings to inner join table similar to query 2
 Identify the top 5 in-demand skills for a data analyst.
 Focus on all job postings.
 Why? Retrieves the top 5 skills with the highest demand in the job market,
 providing insights into the most valuable skills for job seekers.
 */
SELECT
    skills,
    count(jobs.job_id) as demand
FROM 
    job_postings_fact jobs
INNER JOIN skills_job_dim skill_id ON jobs.job_id = skill_id.job_id
INNER JOIN skills_dim skill ON skill_id.skill_id = skill.skill_id
WHERE
    job_title_short='Data Analyst'
 --   AND job_country='India'
GROUP BY
    skill.skills
ORDER BY
    demand DESC
LIMIT 5