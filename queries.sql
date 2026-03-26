-- queries.sql — SQL Analytics Lab
-- Module 3: SQL & Relational Data
--
-- Instructions:
--   Write your SQL query beneath each comment block.
--   Do NOT modify the comment markers (-- Q1, -- Q2, etc.) — the autograder uses them.
--   Test each query locally: psql -h localhost -U postgres -d testdb -f queries.sql
--
-- ============================================================

-- Q1: Employee Directory with Departments
-- List all employees with their department name, sorted by department (asc) then salary (desc).
-- Expected columns: first_name, last_name, title, salary, department_name
-- SQL concepts: JOIN, ORDER BY

SELECT
    e.first_name,
    e.last_name,
    e.title,
    e.salary,
    d.name AS department_name
FROM employees e
JOIN departments d ON e.department_id = d.department_id
ORDER BY
    d.name   ASC,
    e.salary  DESC;


-- Q2: Department Salary Analysis
-- Total salary expenditure by department. Only departments with total > 150,000.
-- Expected columns: department_name, total_salary
-- SQL concepts: GROUP BY, HAVING, SUM

SELECT
    d.name          AS department_name,
    SUM(e.salary)   AS total_salary
FROM employees e
JOIN departments d ON e.department_id = d.department_id
GROUP BY d.name
HAVING SUM(e.salary) > 150000
ORDER BY total_salary DESC;


-- Q3: Highest-Paid Employee per Department
-- For each department, find the employee with the highest salary.
-- Expected columns: department_name, first_name, last_name, salary
-- SQL concepts: Window function (ROW_NUMBER or RANK), CTE

WITH ranked_employees AS (
    SELECT
        d.name          AS department_name,
        e.first_name,
        e.last_name,
        e.salary,
        RANK() OVER (
            PARTITION BY e.department_id
            ORDER BY e.salary DESC
        ) AS salary_rank
    FROM employees e
    JOIN departments d ON e.department_id = d.department_id
)
SELECT
    department_name,
    first_name,
    last_name,
    salary
FROM ranked_employees
WHERE salary_rank = 1
ORDER BY department_name;


-- Q4: Project Staffing Overview
-- All projects with employee count and total hours. Include projects with 0 assignments.
-- Expected columns: project_name, employee_count, total_hours
-- SQL concepts: LEFT JOIN, GROUP BY, COALESCE

SELECT
    p.name                          AS project_name,
    COALESCE(COUNT(pa.employee_id), 0)  AS employee_count,
    COALESCE(SUM(pa.hours_allocated), 0) AS total_hours
FROM projects p
LEFT JOIN project_assignments pa ON p.project_id = pa.project_id
GROUP BY p.project_id, p.name
ORDER BY employee_count DESC, p.name;


-- Q5: Above-Average Departments
-- Departments where average salary exceeds the company-wide average salary.
-- Expected columns: department_name, avg_salary
-- SQL concepts: CTE

WITH company_avg AS (
    SELECT AVG(salary) AS company_wide_avg
    FROM employees
),
dept_avg AS (
    SELECT
        d.name          AS department_name,
        AVG(e.salary)   AS avg_salary
    FROM employees e
    JOIN departments d ON e.department_id = d.department_id
    GROUP BY d.name
)
SELECT
    da.department_name,
    ROUND(da.avg_salary, 2)          AS avg_salary,
    ROUND(ca.company_wide_avg, 2)    AS company_avg
FROM dept_avg da
CROSS JOIN company_avg ca
WHERE da.avg_salary > ca.company_wide_avg
ORDER BY da.avg_salary DESC;


-- Q6: Running Salary Total
-- Each employee's salary and running total within their department, ordered by hire date.
-- Expected columns: department_name, first_name, last_name, hire_date, salary, running_total
-- SQL concepts: Window function (SUM OVER)

SELECT
    d.name          AS department_name,
    e.first_name,
    e.last_name,
    e.hire_date,
    e.salary,
    SUM(e.salary) OVER (
        PARTITION BY e.department_id
        ORDER BY e.hire_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total
FROM employees e
JOIN departments d ON e.department_id = d.department_id
ORDER BY
    d.name,
    e.hire_date;


-- Q7: Unassigned Employees
-- Employees not assigned to any project.
-- Expected columns: first_name, last_name, department_name
-- SQL concepts: LEFT JOIN + NULL check (or NOT EXISTS)

SELECT
    e.first_name,
    e.last_name,
    d.name AS department_name
FROM employees e
JOIN departments d ON e.department_id = d.department_id
LEFT JOIN project_assignments pa ON e.employee_id = pa.employee_id
WHERE pa.assignment_id IS NULL
ORDER BY d.name, e.last_name;


-- Q8: Hiring Trends
-- Month-over-month hire count.
-- Expected columns: hire_year, hire_month, hires
-- SQL concepts: EXTRACT, GROUP BY, ORDER BY

WITH monthly_hires AS (
    SELECT
        EXTRACT(YEAR  FROM hire_date)::INT AS hire_year,
        EXTRACT(MONTH FROM hire_date)::INT AS hire_month,
        COUNT(*) AS hires
    FROM employees
    GROUP BY hire_year, hire_month
)
SELECT
    hire_year,
    hire_month,
    hires
FROM monthly_hires
ORDER BY hire_year, hire_month;


-- Q9: Schema Design — Employee Certifications
-- Design and implement a certifications tracking system.
--
-- Tasks:
-- 1. CREATE TABLE certifications (certification_id SERIAL PK, name VARCHAR NOT NULL, issuing_org VARCHAR, level VARCHAR)
-- 2. CREATE TABLE employee_certifications (id SERIAL PK, employee_id FK->employees, certification_id FK->certifications, certification_date DATE NOT NULL)
-- 3. INSERT at least 3 certifications and 5 employee_certification records
-- 4. Write a query listing employees with their certifications (JOIN across 3 tables)
--    Expected columns: first_name, last_name, certification_name, issuing_org, certification_date

-- 1. Create the certifications lookup table
DROP TABLE IF EXISTS employee_certifications CASCADE;
DROP TABLE IF EXISTS certifications CASCADE;

CREATE TABLE certifications (
    certification_id  SERIAL       PRIMARY KEY,
    name              VARCHAR(150) NOT NULL,
    issuing_org       VARCHAR(150),
    level             VARCHAR(50)  CHECK (level IN ('Beginner', 'Intermediate', 'Advanced'))
);

-- 2. Create the employee_certifications bridge table
CREATE TABLE employee_certifications (
    id                  SERIAL  PRIMARY KEY,
    emp_id              INTEGER NOT NULL REFERENCES employees(employee_id) ON DELETE CASCADE,
    certification_id    INTEGER NOT NULL REFERENCES certifications(certification_id) ON DELETE CASCADE,
    certification_date  DATE    NOT NULL
);

-- 3a. Insert at least 3 certifications
INSERT INTO certifications (name, issuing_org, level) VALUES
('AWS Certified Solutions Architect',    'Amazon Web Services',       'Advanced'),
('TensorFlow Developer Certificate',     'Google',                    'Intermediate'),
('Professional Scrum Master I (PSM I)',  'Scrum.org',                 'Beginner'),
('Certified Data Analyst',               'Microsoft',                 'Intermediate'),
('Docker Certified Associate',           'Docker Inc.',               'Advanced');

-- 3b. Insert at least 5 employee-certification records
--     Using existing employee IDs from the seed data:
--       1  = Layla Haddad    (Senior Software Engineer — Engineering)
--       4  = Tariq Saleh     (DevOps Engineer           — Engineering)
--       5  = Rania Darwish   (Data Engineer             — Engineering)
--       44 = Maha Bdour      (Data Scientist            — Research)
--       46 = Suha Kilani     (ML Engineer               — Research)
--       12 = Mazen Bishara   (Tech Lead                 — Engineering)
INSERT INTO employee_certifications (emp_id, certification_id, certification_date) VALUES
(1,  1, '2023-04-12'),   -- Layla Haddad    → AWS Solutions Architect
(4,  1, '2023-08-20'),   -- Tariq Saleh     → AWS Solutions Architect
(4,  5, '2024-01-15'),   -- Tariq Saleh     → Docker Certified Associate
(5,  2, '2023-11-05'),   -- Rania Darwish   → TensorFlow Developer
(44, 2, '2024-02-28'),   -- Maha Bdour      → TensorFlow Developer
(46, 2, '2024-03-10'),   -- Suha Kilani     → TensorFlow Developer
(12, 3, '2022-09-01'),   -- Mazen Bishara   → PSM I
(44, 4, '2023-07-19');   -- Maha Bdour      → Certified Data Analyst

-- 4. Query: employees with their certifications (3-table JOIN)
SELECT
    e.first_name,
    e.last_name,
    c.name              AS certification_name,
    c.issuing_org,
    ec.certification_date
FROM employees e
JOIN employee_certifications ec ON e.employee_id = ec.emp_id
JOIN certifications           c  ON ec.certification_id = c.certification_id
ORDER BY
    e.last_name,
    e.first_name,
    ec.certification_date;