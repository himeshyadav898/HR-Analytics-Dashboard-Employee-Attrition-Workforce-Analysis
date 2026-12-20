CREATE TABLE hr_data (
    age NUMERIC,
    attrition VARCHAR(10),
    business_travel VARCHAR(50),
    daily_rate NUMERIC,
    department VARCHAR(100),
    distance_from_home VARCHAR(20),
    education NUMERIC,
    education_field VARCHAR(100),
    employee_count NUMERIC,
    employee_number NUMERIC PRIMARY KEY,
    environment_satisfaction NUMERIC,
    gender VARCHAR(20),
    hourly_rate NUMERIC,
    job_involvement NUMERIC,
    job_level NUMERIC,
    job_role VARCHAR(100),
    job_satisfaction NUMERIC,
    marital_status VARCHAR(30),
    monthly_income NUMERIC,
    monthly_rate NUMERIC,
    num_companies_worked NUMERIC,
    over18 VARCHAR(10),
    over_time VARCHAR(10),
    percent_salary_hike NUMERIC,
    performance_rating NUMERIC,
    relationship_satisfaction NUMERIC,
    standard_hours NUMERIC,
    stock_option_level NUMERIC,
    total_working_years NUMERIC,
    training_times_last_year NUMERIC,
    work_life_balance NUMERIC,
    years_at_company NUMERIC,
    years_in_current_role NUMERIC,
    years_since_last_promotion NUMERIC,
    years_with_curr_manager NUMERIC
);


SELECT *
FROM hr_data;

Q1. How many employees are present in the company?
SELECT COUNT(*) AS total_employees
FROM hr_data;

Q2. How many employees are working in each department?
SELECT
    department,
    COUNT(*) AS total_employees
FROM hr_data
GROUP BY department
ORDER BY total_employees DESC;

Q3. Find the number of male and female employees.
SELECT
    gender,
    COUNT(*) AS total_employees
FROM hr_data
GROUP BY gender;

Q4. Find the average monthly salary of employees.
SELECT
    AVG( monthly_income) AS avg_monthly_salary
FROM hr_data;

Q5. Find which job role has the highest attrition.
SELECT
    job_role,
    COUNT(*) AS employees_left
FROM hr_data
WHERE attrition = 'Yes'
GROUP BY job_role
ORDER BY employees_left DESC;

Q6. Compare employee attrition between male and female employees.
SELECT
    gender,
    COUNT(*) AS total_employees,
    SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS employees_left,
    ROUND(
        SUM(CASE WHEN attrition = 'Yes' THEN 1.0 ELSE 0 END)
        / COUNT(*) * 100, 2
    ) AS attrition_rate
FROM hr_data
GROUP BY gender;

Q7. Calculate attrition by age group.
SELECT
    CASE
        WHEN age < 25 THEN 'Under 25'
        WHEN age BETWEEN 25 AND 34 THEN '25-34'
        WHEN age BETWEEN 35 AND 44 THEN '35-44'
        WHEN age BETWEEN 45 AND 54 THEN '45-54'
        ELSE '55+'
    END AS age_group,
    COUNT(*) AS total_employees,
    SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS employees_left
FROM hr_data
GROUP BY age_group
ORDER BY age_group;

Q8. Find the top 5 highest-paid employees in each department.
SELECT *
FROM (
    SELECT
        employee_number,
        department,
        job_role,
        monthly_income,
        DENSE_RANK() OVER (
            PARTITION BY department
            ORDER BY monthly_income DESC
        ) AS salary_rank
    FROM hr_data
) AS ranked_employees
WHERE salary_rank <= 5;


Q9. Rank departments according to attrition rate.
WITH department_attrition AS (
    SELECT
        department,
        COUNT(*) AS total_employees,
        SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS employees_left,
        SUM(CASE WHEN attrition = 'Yes' THEN 1.0 ELSE 0 END)
        / COUNT(*) * 100 AS attrition_rate
    FROM hr_data
    GROUP BY department
)
SELECT
    department,
    ROUND(attrition_rate, 2) AS attrition_rate,
    RANK() OVER (ORDER BY attrition_rate DESC) AS department_rank
FROM department_attrition;