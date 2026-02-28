create database EMS;

use EMS;

-- Table Structures 
-- Table 1: Job Department 
CREATE TABLE JobDepartment ( 
Job_ID INT PRIMARY KEY, 
jobdept VARCHAR(50), 
name VARCHAR(100), 
description TEXT, 
salaryrange VARCHAR(50) 
);

 -- Table 2: Salary/Bonus 
 CREATE TABLE SalaryBonus ( 
 salary_ID INT PRIMARY KEY, 
 Job_ID INT, 
 amount DECIMAL(10,2), 
 annual DECIMAL(10,2), 
 bonus DECIMAL(10,2), 
 CONSTRAINT fk_salary_job FOREIGN KEY (job_ID) 
 REFERENCES JobDepartment(Job_ID) 
 ON DELETE CASCADE ON UPDATE CASCADE 
 );
 
 -- Table 3: Employee 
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
 ON DELETE SET NULL ON UPDATE CASCADE 
 ); 
 
 -- Table 4: Qualification 
 CREATE TABLE Qualification ( 
 QualID INT PRIMARY KEY, 
 Emp_ID INT, 
 Position VARCHAR(50), 
 Requirements VARCHAR(255), 
 Date_In DATE, 
 CONSTRAINT fk_qualification_emp FOREIGN KEY (Emp_ID) 
 REFERENCES Employee(emp_ID) 
 ON DELETE CASCADE ON UPDATE CASCADE 
 ); 
 
 -- Table 5: Leaves 
 CREATE TABLE Leaves ( 
 leave_ID INT PRIMARY KEY, 
 emp_ID INT, 
 date DATE, 
 reason TEXT, 
 CONSTRAINT fk_leave_emp FOREIGN KEY (emp_ID) 
 REFERENCES Employee(emp_ID) 
 ON DELETE CASCADE ON UPDATE CASCADE 
 ); 
 
 -- Table 6: Payroll 
 CREATE TABLE Payroll ( 
 payroll_ID INT PRIMARY KEY, 
 emp_ID INT, 
 job_ID INT, 
 salary_ID INT, 
 leave_ID INT, 
 date DATE, 
 report TEXT, 
 total_amount DECIMAL(10,2), 
 CONSTRAINT fk_payroll_emp FOREIGN KEY (emp_ID) 
 REFERENCES Employee(emp_ID) 
 ON DELETE CASCADE ON UPDATE CASCADE, 
 CONSTRAINT fk_payroll_job FOREIGN KEY (job_ID) 
 REFERENCES JobDepartment(job_ID) 
 ON DELETE CASCADE ON UPDATE CASCADE, 
 CONSTRAINT fk_payroll_salary FOREIGN KEY (salary_ID) 
 REFERENCES SalaryBonus(salary_ID) 
 ON DELETE CASCADE ON UPDATE CASCADE, 
 CONSTRAINT fk_payroll_leave FOREIGN KEY (leave_ID) 
 REFERENCES Leaves(leave_ID) 
 ON DELETE SET NULL ON UPDATE CASCADE 
 );

DESC JOBDEPARTMENT;
DESC SALARYBONUS;
DESC EMPLOYEE;
DESC QUALIFICATION;
DESC LEAVES;
DESC PAYROLL;

SELECT * FROM JOBDEPARTMENT;
SELECT * FROM SALARYBONUS;
SELECT * FROM EMPLOYEE;
SELECT * FROM QUALIFICATION;
SELECT * FROM LEAVES;
SELECT * FROM PAYROLL;

-- ANALYSIS QUESTIONS
-- 1. EMPLOYEE INSIGHTS
-- How many unique employees are currently in the system?
SELECT COUNT(DISTINCT emp_id) 
FROM EMPLOYEE;

-- Which departments have the highest number of employees?
SELECT j.jobdept, COUNT(e.emp_id) as EMP_COUNT
FROM EMPLOYEE e JOIN JOBDEPARTMENT J 
ON e.job_id = j.job_id
GROUP BY J.jobdept
order by EMP_COUNT DESC;

-- What is the average salary per department?
SELECT j.jobdept, ROUND(avg(sb.amount),2) as AVG_SALARY
FROM jobdepartment J JOIN salarybonus sb
ON j.job_id = sb.job_id
GROUP BY J.jobdept;

-- Who are the top 5 highest-paid employees?
SELECT e.emp_id, CONCAT(e.firstname,' ',e.lastname) AS EMPLOYEE_NAME, sb.amount AS SALARY 
FROM employee e 
JOIN Payroll p ON e.emp_id = p.emp_id
JOIN SALARYBONUS SB ON SB.SALARY_ID = P.SALARY_ID
ORDER BY SALARY DESC
LIMIT 5;

-- What is the total salary expenditure across the company?
SELECT SUM(SB.AMOUNT) AS TOTAL_EXPENDITURES
FROM SALARYBONUS SB;

-- 2. JOB ROLE AND DEPARTMENT ANALYSIS
-- How many different job roles exist in each department?
SELECT JOBDEPT, COUNT(JOB_ID) as job_role
from jobdepartment
GROUP BY JOBDEPT;

-- What is the average salary range per department?
SELECT J.JOBDEPT, ROUND(AVG(SB.AMOUNT),2) AS AVG_SALARY
FROM JOBDEPARTMENT J JOIN SALARYBONUS SB  
ON J.JOB_ID = SB.JOB_ID
GROUP BY J.JOBDEPT;

-- Which job roles offer the highest salary?
SELECT J.NAME AS JOB_ROLE, MAX(SB.AMOUNT) AS HIGHEST_SALARY
FROM JOBDEPARTMENT J JOIN SALARYBONUS SB 
ON J.JOB_ID = SB.JOB_ID
GROUP BY J.NAME
ORDER BY HIGHEST_SALARY DESC
LIMIT 10;
 

-- Which departments have the highest total salary allocation?
SELECT J.JOBDEPT, SUM(SB.AMOUNT) AS HIGHEST_TOTAL_SAL
FROM JOBDEPARTMENT J JOIN SALARYBONUS SB
ON J.JOB_ID = SB.JOB_ID
GROUP BY J.JOBDEPT
ORDER BY HIGHEST_TOTAL_SAL DESC;

-- 3. QUALIFICATION AND SKILLS ANALYSIS
-- How many employees have at least one qualification listed?
SELECT COUNT(DISTINCT EMP_ID) AS QUALIFIED_EMPLOYEES
FROM QUALIFICATION;

-- Which positions require the most qualifications?
SELECT POSITION, COUNT(*) AS QUALIFICATION_COUNT
FROM QUALIFICATION
GROUP BY POSITION
ORDER BY QUALIFICATION_COUNT DESC;

-- Which employees have the highest number of qualifications?
SELECT E.EMP_ID, CONCAT(E.FIRSTNAME,' ',E.LASTNAME) AS EMPLOYEE_NAME,
COUNT(Q.QUALID) AS TOTAL_QUALIFICATIONS
FROM EMPLOYEE E JOIN QUALIFICATION Q 
ON E.EMP_ID = Q.EMP_ID
GROUP BY E.EMP_ID
ORDER BY TOTAL_QUALIFICATIONS DESC;

-- 4. LEAVE AND ABSENCE PATTERNS
-- Which year had the most employees taking leaves?
SELECT Year(Date) as YEAR,
	COUNT(DISTINCT EMP_ID) AS EMPLOYEE_ON_LEAVES
FROM LEAVES
GROUP BY YEAR
ORDER BY EMPLOYEE_ON_LEAVES DESC;

-- What is the average number of leave days taken by its employees per department?
SELECT J.JOBDEPT AS DEPT, 
	COUNT(L.LEAVE_ID) / COUNT(DISTINCT E.EMP_ID) AS AVG_LEAVE_DAYS
FROM EMPLOYEE E JOIN JOBDEPARTMENT J  
ON E.JOB_ID = J.JOB_ID 
LEFT JOIN LEAVES L 
ON E.EMP_ID = L.EMP_ID
GROUP BY J.JOBDEPT;

-- Which employees have taken the most leaves?
SELECT E.EMP_ID,
	CONCAT(E.FIRSTNAME,' ',E.LASTNAME) AS EMPLOYEE_NAME,
    COUNT(L.LEAVE_ID) AS TOTAL_LEAVES
FROM EMPLOYEE E JOIN LEAVES L 
ON E.EMP_ID = L.EMP_ID
GROUP BY E.EMP_ID
ORDER BY TOTAL_LEAVES DESC;

-- What is the total number of leave days taken company-wide?
SELECT COUNT(*) AS TOTAL_LEAVE_DAYS
FROM LEAVES;

-- How do leave days correlate with payroll amounts?
SELECT E.EMP_ID, COUNT(L.LEAVE_ID) AS LEAVE_DAYS,
AVG(P.TOTAL_AMOUNT) AS AVG_PAYROLL
FROM EMPLOYEE E
LEFT JOIN LEAVES L 
ON E.EMP_ID = L.EMP_ID
LEFT JOIN PAYROLL AS P 
ON E.EMP_ID = P.EMP_ID
GROUP BY E.EMP_ID; 

-- 5. PAYROLL AND COMPENSATION ANALYSIS
-- What is the total monthly payroll processed?
SELECT Year(DATE) AS YEAR, Month(DATE) AS MONTH, 
SUM(TOTAL_AMOUNT) AS MONTHLY_PAYROLL
FROM PAYROLL
GROUP BY YEAR, MONTH
ORDER BY YEAR, MONTH;

-- What is the average bonus given per department?
SELECT J.JOBDEPT AS DEPT,
ROUND(AVG(SB.BONUS),2) AS AVG_BONUS
FROM JOBDEPARTMENT J 
JOIN SALARYBONUS SB 
ON J.JOB_ID = SB.JOB_ID
GROUP BY J.JOBDEPT;

-- Which department receives the highest total bonuses?
SELECT J.JOBDEPT AS DEPT,
SUM(SB.BONUS) AS TOTAL_BONUS
FROM JOBDEPARTMENT J 
JOIN SALARYBONUS SB 
ON J.JOB_ID = SB.JOB_ID
GROUP BY J.JOBDEPT
ORDER BY TOTAL_BONUS DESC;

-- What is the average value of total_amount after considering leave deductions?
SELECT AVG(TOTAL_AMOUNT) AS AVG_NET_PAY
FROM PAYROLL;