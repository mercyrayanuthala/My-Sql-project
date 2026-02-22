create database projectdb;
use projectdb;

select * from qualification;

CREATE TABLE JobDepartment (
    Job_ID INT PRIMARY KEY,
    jobdept VARCHAR(50),
    name VARCHAR(100),
    description TEXT,
    salaryrange VARCHAR(50)
);
select * from jobDepartment;

CREATE TABLE SalaryBonus (
    salary_ID INT PRIMARY KEY,
    Job_ID INT,
    amount DECIMAL(10,2),
    annual DECIMAL(10,2),
    bonus DECIMAL(10,2),
    CONSTRAINT fk_salary_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(Job_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);
select * from salarybonus;

CREATE TABLE Employee (
    emp_ID INT PRIMARY KEY,
    firstname VARCHAR(50),
    lastname VARCHAR(50),
    gender VARCHAR(10),
    age INT,
    contact_add VARCHAR(100),
    emp_email VARCHAR(100) UNIQUE,
    emp_pass VARCHAR(50),
    Job_ID INT,
    CONSTRAINT fk_employee_job FOREIGN KEY (Job_ID)
        REFERENCES JobDepartment(Job_ID)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);
select * from employee;

CREATE TABLE Qualification (
    QualID INT PRIMARY KEY,
    Emp_ID INT,
    Position VARCHAR(50),
    Requirements VARCHAR(255),
    Date_In DATE,
    CONSTRAINT fk_qualification_emp FOREIGN KEY (Emp_ID)
        REFERENCES Employee(emp_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);
select * from Qualification;

CREATE TABLE Leaves (
    leave_ID INT PRIMARY KEY,
    emp_ID INT,
    date DATE,
    reason TEXT,
    CONSTRAINT fk_leave_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);
select * from leaves;
CREATE TABLE Payroll (
    payroll_ID INT PRIMARY KEY,
    emp_ID INT,
    job_ID INT,
    salary_ID INT,
    leave_ID INT,
    date DATE,
    report TEXT,
    total_amount DECIMAL(10,2),
    CONSTRAINT fk_payroll_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(job_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_salary FOREIGN KEY (salary_ID) REFERENCES SalaryBonus(salary_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_leave FOREIGN KEY (leave_ID) REFERENCES Leaves(leave_ID)
        ON DELETE SET NULL ON UPDATE CASCADE
);
select * from Payroll;

--  Analysis Questions
-- 1. EMPLOYEE INSIGHTS
-- How many unique employees are currently in the system?
SELECT count(DISTINCT
   firstname, lastname,emp_id) as employee_count_unique
FROM
    employee;

-- Which departments have the highest number of employees?
SELECT 
JD.JOBDEPT AS DEPARTMENT,
COUNT(E.EMP_ID) AS NUMBEROFEMPLOYEES
FROM JOBDEPARTMENT JD JOIN EMPLOYEE E ON E.JOB_ID=JD.JOB_ID
GROUP BY JD.JOBDEPT 
ORDER BY  NUMBEROFEMPLOYEES DESC;


-- What is the average salary per department?

SELECT 
JD.JOBDEPT AS DEPARTMENT,
AVG(AMOUNT) AS AVERAGESALARY
FROM JOBDEPARTMENT JD JOIN SALARYBONUS PR ON PR.JOB_ID=JD.JOB_ID
GROUP BY JD.JOBDEPT 
ORDER BY  AVERAGESALARY DESC;

-- Who are the top 5 highest-paid employees?
 
SELECT 
    e.firstname,
    e.lastname,
    s.amount,
    s.annual,
    s.bonus,
    (s.annual + s.bonus) AS total_composition,
    d.jobdept as departmemt
FROM
    employee e
        JOIN
    salarybonus s ON e.job_id = s.job_id
        JOIN
    jobdepartment d ON e.job_id = d.job_id
ORDER BY total_composition DESC
LIMIT 5;

-- What is the total salary expenditure across the company?

select sum(amount+annual+bonus) as total_expenditure
from salarybonus;

-- 2. JOB ROLE AND DEPARTMENT ANALYSIS
-- How many different job roles exist in each department?
select jobdept as department,count(distinct job_id)as job_role from jobdepartment
group by jobdept;

-- What is the average salary range per department?
SELECT 
    JD.jobdept AS department,
    AVG(SB.amount + SB.annual + SB.bonus) AS average_total_salary
FROM JobDepartment JD
JOIN SalaryBonus SB ON JD.Job_ID = SB.Job_ID
GROUP BY JD.jobdept;
SELECT * FROM JOBDEPARTMENT;
SELECT 
    jobdept AS Department,
    AVG(
        (CAST(SUBSTRING_INDEX(salaryrange, '-', 1) AS UNSIGNED) + 
         CAST(SUBSTRING_INDEX(salaryrange, '-', -1) AS UNSIGNED)) / 2
    ) AS AvgSalaryRange
FROM 
    JobDepartment
GROUP BY 
    jobdept;


-- Which job roles offer the highest salary?
SELECT 
    d.name AS job_role, (s.annual + s.bonus) AS salary
FROM
    jobdepartment d
        JOIN
    salarybonus s ON d.job_id = s.job_id
ORDER BY salary DESC
LIMIT 1;


-- Which departments have the highest total salary allocation?
SELECT 
    d.jobdept AS ddepartment,
    SUM(s.annual + s.bonus) AS total_salry
FROM
    jobdepartment d
        JOIN
    salarybonus s ON s.job_id = d.job_id
GROUP BY d.jobdept
ORDER BY total_salry DESC
LIMIT 1;

-- 3. QUALIFICATION AND SKILLS ANALYSIS
-- How many employees have at least one qualification listed?
select count(distinct Emp_id) from qualification;

-- Which positions require the most qualifications?
SELECT 
    Position,
    SUM(LENGTH(Requirements) - LENGTH(REPLACE(Requirements, ' ', '')) + 1)AS TotalQualifications
FROM 
    Qualification
GROUP BY 
    Position
ORDER BY 
    TotalQualifications DESC
    limit 1;
    
select * from qualification;

-- What is the average number of qualifications per department?
SELECT 
    d.jobdept AS Department,
    ROUND(SUM(LENGTH(q.Requirements) - LENGTH(REPLACE(q.Requirements, ' ', '')) + 1) / COUNT(DISTINCT e.emp_ID), 2) AS AvgQualifications
FROM 
    Qualification q
JOIN 
    Employee e ON q.Emp_ID = e.emp_ID
JOIN 
    JobDepartment d ON e.Job_ID = d.Job_ID
GROUP BY 
    d.jobdept
ORDER BY 
    AvgQualifications DESC;

 

-- 4. LEAVE AND ABSENCE PATTERNS
-- Which year had the most employees taking leaves?
select year(date) as leave_year,
count(*) as total_leaves from leaves group by year(date) order by total_leaves desc limit 3;

-- What is the average number of leave days taken by its employees per department?
select * from leaves;
select 
d.jobdept as department ,
count(l.leave_id)*1.0/count(distinct l.emp_id) as average_leaves_days_for_employee
from leaves l 
join employee e on l.emp_id=e.emp_id
join  jobdepartment d on e.job_id=d.job_id
group by department;


-- Which employees have taken the most leaves?
SELECT 
    e.emp_id,
    e.firstname,
    e.lastname,
    COUNT(l.leave_id) AS total_leaves
FROM
    employee e
        JOIN
    leaves l ON e.emp_id = l.emp_id
GROUP BY e.emp_id , e.firstname , e.lastname
HAVING total_leaves = (SELECT 
        MAX(leave_count)
    FROM
        (SELECT 
            COUNT(*) AS leave_count
        FROM
            leaves
        GROUP BY emp_id) AS leave_total);
        
        
-- What is the total number of leave days taken company-wide?
SELECT 
    COUNT(*) AS total_leaves
FROM
    leaves;

-- How do leave days correlate with payroll amounts?
WITH LeaveDays AS (
    SELECT 
        emp_ID, 
        COUNT(*) AS TotalLeaveDays
    FROM 
        Leaves
    GROUP BY 
        emp_ID
),
PayrollTotals AS (
    SELECT 
        emp_ID, 
        SUM(total_amount) AS TotalPayroll
    FROM 
        Payroll
    GROUP BY 
        emp_ID
)
SELECT 
    l.emp_ID,
    l.TotalLeaveDays,
    p.TotalPayroll
FROM 
    LeaveDays l
JOIN 
    PayrollTotals p ON l.emp_ID = p.emp_ID
ORDER BY 
    l.TotalLeaveDays DESC;

-- 5. PAYROLL AND COMPENSATION ANALYSIS
-- What is the total monthly payroll processed?
SELECT 
    DATE_FORMAT(date, '%Y-%m') AS PayrollMonth,
    SUM(total_amount) AS TotalMonthlyPayroll
FROM 
    Payroll
GROUP BY 
    DATE_FORMAT(date, '%Y-%m')
ORDER BY 
    PayrollMonth;

    
-- What is the average bonus given per department?
SELECT 
    jd.JobDept,
    AVG(sb.Bonus) AS AvgBonus
FROM 
    SalaryBonus sb
JOIN 
    JobDepartment jd ON sb.Job_ID = jd.Job_ID
GROUP BY 
    jd.JobDept
ORDER BY 
    AvgBonus DESC;

-- Which department receives the highest total bonuses?
SELECT 
    jd.jobdept AS Department,
    SUM(sb.bonus) AS TotalBonus
FROM 
    SalaryBonus sb
JOIN 
    JobDepartment jd ON sb.Job_ID = jd.Job_ID
GROUP BY 
    jd.jobdept
ORDER BY 
    TotalBonus DESC
LIMIT 1;

-- What is the average net salary after all deductions?
SELECT 
    AVG(total_amount) AS AverageNetSalary
FROM 
    Payroll;
-- 6. EMPLOYEE PERFORMANCE AND GROWTH
-- Which year had the highest number of employee promotions?
SELECT 
    YEAR(Date_In) AS PromotionYear,
    COUNT(*) AS PromotionCount
FROM 
    Qualification
GROUP BY 
    YEAR(Date_In)
ORDER BY 
    PromotionCount DESC
LIMIT 1;
























