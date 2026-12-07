/*
Question:What are the most optimal skills to learn (aka it's in high demand and a high-paying skill)?
Identify skills in high demand and associated with high average salaries for 
Data Analyst roles   
Concentrates on remote positions with specified salaries   
Why? Targets skills that offer job security (high demand) and 
financial benefits (high salaries), offering strategic insights for career development 
in data analysis 
*/
WITH demanding_skills AS (
    SELECT
        skill.skill_id,
        skill.skills,
        COUNT(jobs.job_id) AS demand
    FROM job_postings_fact jobs
    INNER JOIN skills_job_dim sj
        ON jobs.job_id = sj.job_id
    INNER JOIN skills_dim skill
        ON sj.skill_id = skill.skill_id
    WHERE job_title_short = 'Data Analyst'
    GROUP BY skill.skill_id, skill.skills
),

top_paying_skills AS (
    SELECT
        skill.skill_id,
        skill.skills,
        ROUND(AVG(salary_year_avg), 0) AS avg_salary
    FROM job_postings_fact jobs
    INNER JOIN skills_job_dim sj
        ON jobs.job_id = sj.job_id
    INNER JOIN skills_dim skill
        ON sj.skill_id = skill.skill_id
    WHERE job_title_short = 'Data Analyst'
        AND salary_year_avg IS NOT NULL
    GROUP BY skill.skill_id, skill.skills
)

SELECT
    d_skill.skill_id,
    d_skill.skills,
    t_skill.avg_salary,
    d_skill.demand
FROM demanding_skills d_skill
INNER JOIN top_paying_skills t_skill
    ON d_skill.skill_id = t_skill.skill_id
WHERE
    d_skill.demand>10
ORDER BY
    t_skill.avg_salary DESC,
    d_skill.demand DESC;
