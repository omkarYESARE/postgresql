# Introduction
📊 Dive into the data job market! Focusing on data analyst roles, this project explores 💰 top-paying jobs, 🔥 in-demand skills, and 📈 where high demand meets high salary in data analytics.   
🔍 SQL queries? Check them out here:    [project_sql folder](/project_sql/)

# Background
Driven by a quest to navigate the data analyst job market more effectively, this project was born from a desire to pinpoint top-paid and in-demand skills, streamlining others work to find optimal jobs.  

Data hails from my [SQL Course](https://lukebarousse.com/sql). It's packed with insights on job titles, salaries, locations, and essential skills.  
 ### The questions I wanted to answer through my SQL queries were:
 1. What are the top-paying data analyst jobs?
 2. What skills are required for these top-paying jobs?
 3. What skills are most in demand for data analysts?
 4. Which skills are associated with higher salaries?
 5. What are the most optimal skills to learn?

 # Tools I Used
 For my deep dive into the data analyst job market, I harnessed the power of several key tools:   
 - **SQL**: The backbone of my analysis, allowing me to query the database and unearth critical insights.   
 - **PostgreSQL**: The chosen database management system, ideal for handling the job posting data.   
 - **Visual Studio Code**: My go-to for database management and executing SQL queries.   
 - **Git & GitHub**: Essential for version control and sharing my SQL scripts and analysis, ensuring collaboration and project tracking.  

 # The Analysis
Each query for this project aimed at investigating specific aspects of the data analyst job market. Here's how I approached each question:

### 1. Top Paying Data Analyst Jobs
To identify the highest-paying roles, I filtered data analyst positions by average yearly salary and location, focusing on remote jobs. This query highlights the high paying opportunities in the field.

```sql 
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
```
Here's the breakdown of the top data analyst jobs in 2023:
- **Wide Salary Range:** Top 10 paying data analyst roles span from $184,000 to $650,000, indicating significant salary potential in the field.
- **Diverse Employers:** Companies like SmartAsset, Meta, and AT&T are among those offering high salaries, showing a broad interest across different industries.
- **Job Title Variety:** There's a high diversity in job titles, from Data Analyst to Director of Analytics, reflecting varied roles and specializations within data analytics.

![top paying roles](assets\top_paying_jobs_bar_chart_dark.png)

*Bar graph visualizing the salary for the top 10 salaries for data analysts; ChatGPT generated this graph from my SQL query results*

### 2. Skills for Top Paying Jobs

To understand what skills are required for the top-paying jobs, I joined the job postings with the skills data, providing insights into what employers value for high-compensation roles

```sql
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
```
- SQL – 5 occurrences
- Excel – 5 occurrences
- Python – 3 occurrences
- Flow, R, Word – 2 occurrences each
- Remaining skills – 1 occurrence each

![top skills](assets\MatplotlibChart.png)

### 3. In-Demand Skills for Data Analysts

This query helped identify the skills most frequently requested in job postings, directing focus to areas with high demand

```sql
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
```

#### Here's the breakdown of the most demanded skills for data analysts in 2023   
• SQL and Excel remain fundamental, emphasizing the need for strong foundational skills in data processing and spreadsheet manipulation.   
• Programming and Visualization Tools like Python, Tableau, and Power BI are essential, pointing towards the increasing importance of technical skills in data storytelling and decision support.  

| SKILLS | DEMAND |
| -------|--------|
| SQL    | 92628  |
| EXCLE  | 67031  |
| PYTHONE| 57326  |
| TABLEAU| 46554  |
| POWERBI| 39468  |

*Table for demand for top 5 Data-Analyst skills in job posting*

### 4. Top paying skills

Exploring the average salaries associated with different skills revealed which skills are the highest paying

```sql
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
LIMIT 10
```
Here's a breakdown of the results for top paying skills for Data Analysts: 
- High Demand for Big Data & ML Skills: Top salaries are commanded by analysts skilled in big data technologies (PySpark, Couchbase), machine learning tools (DataRobot, Jupyter), and Python libraries (Pandas, NumPy), reflecting the industry's high valuation of data processing and predictive modeling capabilities.   
- Software Development & Deployment Proficiency: Knowledge in development and deployment tools (GitLab, Kubernetes, Airflow) indicates a lucrative crossover between data analysis and engineering, with a premium on skills that facilitate automation and efficient data pipeline management.   
- Cloud Computing Expertise: Familiarity with cloud and data engineering tools (Elasticsearch, Databricks, GCP) underscores the growing importance of cloud-based analytics environments, suggesting that cloud proficiency significantly boosts earning potential in data analytics.

| Skills | Average Salary ($) |
| -------|--------------------|
| pyspark|208,172             |
|bitbucket|189,155|
|couchbase|160,515|
|watson|160,515|
|datarobot|155,486|
|gitlab|154,500|
|swift|153,750|
|jupyter|152,777|
|pandas|151,821|
|elasticsearch|145,000|

Table caption: Table of the average salary for the top 10 paying skills for data analysts

### 5. Most Optimal Skills to Learn
Combining insights from demand and salary data, this query aimed to pinpoint skills that are both in high demand and have high salaries, offering a strategic focus for skill development

```sql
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
```

|skill_id| skill | avg_salary($) | demand |
|--------|-------|---------------|--------|
|224|svn|400000|58|
| 38 | solidity | 176000 | 50 |
| 65 | couchbase | 160515 | 22 |
| ... |... |... |... |

*All the outputs are not in the above table*

Table caption: Table of the most optimal skills for data analyst sorted by salar

Here's a breakdown of the most optimal skills for Data Analysts in 2023:   
- High-Demand Programming Languages: Python and R stand out for their high demand, with demand counts of 236 and 148 respectively. Despite their high demand, their average salaries are around $101,397 for Python and $100,499 for R, indicating that proficiency in these languages is highly valued but also widely available.   
- Cloud Tools and Technologies: Skills in specialized technologies such as Snowflake, Azure, AWS, and BigQuery show significant demand with relatively high average salaries, pointing towards the growing importance of cloud platforms and big data technologies in data analysis.   
- Business Intelligence and Visualization Tools: Tableau and Looker, with demand counts of 230 and 49 respectively, and average salaries around $99,288 and $103,795, highlight the critical role of data visualization and business intelligence in deriving actionable insights from data.   
- Database Technologies: The demand for skills in traditional and NoSQL databases (Oracle, SQL Server, NoSQL) with average salaries ranging from $97,786 to $104,534, reflects the enduring need for data storage, retrieval, and management expertise.  

# What I Learned

Throughout this adventure, I've turbocharged my SQL toolkit with some serious firepower:

- **⚙️ Complex Query Crafting:** Mastered the art of advanced SQL, merging tables like a pro and wielding WITH clauses for ninja-level temp table maneuvers.
- **📊 Data Aggregation:** Got cozy with GROUP BY and turned aggregate functions like COUNT() and AVG() into my data-summarizing sidekicks.
- **💡 Analytical Wizardry:** Leveled up my real-world puzzle-solving skills, turning questions into actionable, insightful SQL queries.

# Conclusions

### Insights
1. **Top-Paying Data Analyst Jobs**: The highest-paying jobs for data analysts that allow remote work offer a wide range of salaries, the highest at $650,000!
2. **Skills for Top-Paying Jobs**: High-paying data analyst jobs require advanced proficiency in SQL, suggesting it's a critical skill for earning a top salary.
3. **Most In-Demand Skills**: SQL is also the most demanded skill in the data analyst job market, thus making it essential for job seekers.
4. **Skills with Higher Salaries**: Specialized skills, such as SVN and Solidity, are associated with the highest average salaries, indicating a premium on niche expertise.
5. **Optimal Skills for Job Market Value**: SQL leads in demand and offers for a high average salary, positioning it as one of the most optimal skills for data analysts to learn to maximize their market value.

### Closing Thoughts

This project enhanced my SQL skills and provided valuable insights into the data analyst job market. The findings from the analysis serve as a guide to prioritizing skill development and job search efforts. Aspiring data analysts can better position themselves in a competitive job market by focusing on high-demand, high-salary skills. This exploration highlights the importance of continuous learning and adaptation to emerging trends in the field of data analytics.