-- MySQL Assignment 2: Querying Data
-- Based on the supplied Assignment 1 schema and four original employees.
-- The extra employees/department/location below are synthetic practice records
-- added to demonstrate the Assignment 2 filters, aggregates, joins, and NULL case.
-- Safe setup: no DROP statements and no deletion of existing rows.

CREATE DATABASE IF NOT EXISTS EmployeeRecordsDB;
USE EmployeeRecordsDB;

CREATE TABLE IF NOT EXISTS Departments_Info (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS Locations (
    location_id INT PRIMARY KEY AUTO_INCREMENT,
    location VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(50) NOT NULL,
    gender ENUM('M', 'F') NOT NULL,
    age INT NOT NULL,
    date_of_joining DATE DEFAULT (CURRENT_DATE),
    designation VARCHAR(150),
    department_id INT,
    location_id INT,
    salary DECIMAL(10,2),
    email VARCHAR(100),
    CONSTRAINT chk_employee_age CHECK (age >= 18),
    CONSTRAINT fk_department
        FOREIGN KEY (department_id) REFERENCES Departments_Info(department_id),
    CONSTRAINT fk_location
        FOREIGN KEY (location_id) REFERENCES Locations(location_id)
);

INSERT IGNORE INTO Departments_Info (department_id, department_name) VALUES
(101, 'HR'),
(102, 'Software'),
(103, 'Finance'),
(104, 'Marketing'); -- intentionally unstaffed for the join/count exercises

INSERT IGNORE INTO Locations (location_id, location) VALUES
(1, 'Kochi'),
(2, 'Calicut'),
(3, 'Trivandrum'),
(4, 'Bengaluru'); -- intentionally unstaffed for the right-join exercise

-- Original four employee records from Assignment 1.
INSERT IGNORE INTO employees
(employee_id, employee_name, gender, age, date_of_joining, designation,
 department_id, location_id, salary, email)
VALUES
(1, 'Rahul Sharma', 'M', 28, '2024-01-15', 'Software Engineer', 102, 3, 45000.00, 'rahul@gmail.com'),
(2, 'Priya Nair',   'F', 32, '2023-06-10', 'HR Manager',         101, 1, 55000.00, 'priya@gmail.com'),
(3, 'John Smith',   'M', 40, '2022-03-20', 'Financial Analyst',  103, 2, 60000.00, 'john@gmail.com'),
(4, 'Anu Thomas',   'F', 25, CURRENT_DATE,  'HR Executive',       101, 1, 35000.00, 'anu@gmail.com');

-- Synthetic records to exercise Assignment 2 conditions absent from the original data.
INSERT IGNORE INTO employees
(employee_id, employee_name, gender, age, date_of_joining, designation,
 department_id, location_id, salary, email)
VALUES
(5, 'Maya Krishnan', 'F', 29, '2015-05-10', 'Financial Analyst', 103, 1, 72000.00, NULL),
(6, 'Arjun Menon',   'M', 36, '2014-11-02', 'Finance Manager',   103, 2, 78000.00, NULL),
(7, 'Devika Rao',    'F', 24, '2018-02-11', 'Business Analyst',  102, 3, 65000.00, NULL),
(8, 'Sanjay Pillai', 'M', 31, '2018-06-20', 'Data Analyst',      102, 1, 54000.00, NULL),
(9, 'Nisha Das',     'F', 25, '2018-10-05', NULL,                102, 3, 47000.00, NULL),
(10,'Amit Bose',     'M', 29, '2017-04-08', 'Software Engineer', 102, 3, 90000.00, NULL),
(11,'Sara Mathew',   'F', 27, '2019-05-01', 'Software Engineer', 102, 3, 86000.00, NULL);

-- Fill the one intentionally missing designation in the added practice records.
UPDATE employees
SET designation = 'Data Scientist'
WHERE employee_id = 9 AND designation IS NULL;

-- 1. Distinct salary values
SELECT DISTINCT salary
FROM employees
ORDER BY salary;

-- 2. Column aliases
SELECT employee_name, age AS Employee_Age, salary AS Employee_Salary
FROM employees;

-- 3. Salary above 50000 and hired before 2016-01-01
SELECT employee_name, salary, date_of_joining
FROM employees
WHERE salary > 50000 AND date_of_joining < '2016-01-01';

-- 4. Employees ordered by department ascending, salary descending
SELECT employee_id, employee_name, department_id, salary
FROM employees
ORDER BY department_id ASC, salary DESC;

-- 5. First five employees hired in 2018 (chronological)
SELECT employee_id, employee_name, date_of_joining
FROM employees
WHERE date_of_joining >= '2018-01-01' AND date_of_joining < '2019-01-01'
ORDER BY date_of_joining ASC
LIMIT 5;

-- 6. Total salary in Finance
SELECT SUM(e.salary) AS Finance_Salary_Total
FROM employees e
JOIN Departments_Info d ON d.department_id = e.department_id
WHERE d.department_name = 'Finance';

-- 7. Minimum employee age
SELECT MIN(age) AS Minimum_Age
FROM employees;

-- 8. Maximum salary for each location, including locations without employees
SELECT l.location, MAX(e.salary) AS Maximum_Salary
FROM Locations l
LEFT JOIN employees e ON e.location_id = l.location_id
GROUP BY l.location_id, l.location
ORDER BY l.location_id;

-- 9. Average salary per designation containing 'Analyst'
SELECT designation, AVG(salary) AS Average_Salary
FROM employees
WHERE designation LIKE '%Analyst%'
GROUP BY designation
ORDER BY designation;

-- 10. Departments with fewer than three employees, including empty departments
SELECT d.department_id, d.department_name, COUNT(e.employee_id) AS Employee_Count
FROM Departments_Info d
LEFT JOIN employees e ON e.department_id = d.department_id
GROUP BY d.department_id, d.department_name
HAVING COUNT(e.employee_id) < 3
ORDER BY d.department_id;

-- 11. Locations where female employees' average age is below 30
SELECT l.location, AVG(e.age) AS Average_Female_Age
FROM Locations l
JOIN employees e ON e.location_id = l.location_id
WHERE e.gender = 'F'
GROUP BY l.location_id, l.location
HAVING AVG(e.age) < 30
ORDER BY l.location_id;

-- 12. Employees assigned to a department (inner join)
SELECT e.employee_name, e.designation, d.department_name
FROM employees e
INNER JOIN Departments_Info d ON d.department_id = e.department_id
ORDER BY d.department_id, e.employee_name;

-- 13. All departments with employee totals, including empty departments
SELECT d.department_id, d.department_name, COUNT(e.employee_id) AS Employee_Count
FROM Departments_Info d
LEFT JOIN employees e ON e.department_id = d.department_id
GROUP BY d.department_id, d.department_name
ORDER BY d.department_id;

-- 14. All locations and assigned employees; NULL for locations with no employees
SELECT l.location, e.employee_name
FROM employees e
RIGHT JOIN Locations l ON e.location_id = l.location_id
ORDER BY l.location_id, e.employee_name;
