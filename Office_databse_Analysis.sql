-- 1.1: Retrieve all the data from tables in office_database
Select * from public.customer;
Select * from public.departments;
Select * from public.departments_dup;
Select * from public.dept_emp;
Select * from public.dept_manager;
Select * from public.dept_manager_dup;
Select * from Sales

-- 2.1: Retrieve a list of all employees that are not managers

Select * from employees
where emp_no not in (select emp_no from dept_manager)

-- 2.2: Retrieve all columns in the sales table for customers above 60 years old
select *  from sales join customer c on sales.customer_id = c.customer_id 
where c.age > 60



-- Returns the count of customers
SELECT customer_id, COUNT(*)
FROM sales
GROUP BY customer_id
ORDER BY COUNT(*) DESC;

					  
-- 2.3: Retrieve a list of all manager's employees number, first and last names
select d.emp_no, e.first_name, e.last_name  from dept_manager d
join employees e on e.emp_no = d.emp_no

-- Exercise 2.2: Retrieve a list of all managers that were 
-- employed between 1st January, 1990 and 1st January, 1995
select * from  dept_manager 
where from_date between '1990-01-01'  AND '1995-01-01'

-- 3.1: Retrieve a list of all customers living in the southern region
select * from Customer where customer.region = 'South'


-- 3.2: Retrieve a list of managers, their first, last, and their department names


Select d.dept_no,e.first_name,e.last_name, d.dept_name 
from departments d 
join dept_manager dm  using (dept_no)
join employees e  using (emp_no)



-- 4.1: Retrieve the first name, last name and average salary of all employees

Select e.first_name,e.last_name, Round(avg(s.salary),2) from employees e
join salaries s using (emp_no)
group by e.first_name,e.last_name
-- 4.1: Retrieve a list of customer_id, product_id, order_line and the name of the customer
 Select c.customer_id, s.order_id, s.product_id, s.order_line 
 from customer c 
 join sales s using (customer_id)


--  Return a list of all employees who are in Customer Service department

-- Returns data from the dept_emp and departments tables
SELECT * FROM dept_emp; de
SELECT * FROM departments; d
Select * from employees

-- Solution

Select e.first_name, e.last_name, d.dept_name from departments d
join dept_emp using (dept_no)
join employees e using (emp_no) 
where d.dept_name = 'Customer Service'



-- Retrieve a list of all managers who became managers after 
-- the 1st of January, 1985 and are in the Finance or HR department

-- Returns data from the departments and dept_manager tables
SELECT * 
FROM dept_manager
WHERE from_date > '1985-01-01' 
  AND dept_no IN (
      SELECT dept_no 
      FROM departments
      WHERE dept_name IN ('Finance', 'Human Resources')
  );


-- Retrieve a list of all employees that earn above 120,000
SELECT emp_no, salary FROM salaries
WHERE salary > 120000;

---Retrieve a list of all employees that earn above 120,000
-- and are in the Finance or HR departments

SELECT emp_no, salary FROM salaries
WHERE salary > 120000
AND emp_no IN (SELECT emp_no FROM dept_emp
				WHERE dept_no IN ('d002','d003'));

-- Exercise 5.5: Retrieve the average salary of these employees
SELECT emp_no, Round(AVG(salary)) FROM salaries
WHERE salary > 120000
AND emp_no IN (SELECT emp_no FROM dept_emp
				WHERE dept_no IN ('d002','d003'))
group by salaries.emp_no;

-- 6.1: Return a list of all employees number, first and last name.
-- Also, return the average salary of all the employees and average salary
-- of each employee

-- Retrieve all the records in the salaries table
SELECT * FROM salaries;

-- Return the employee number, first and last names and average
-- salary of all employees
SELECT e.emp_no, e.first_name, e.last_name, 
(SELECT ROUND(AVG(salary), 2) FROM salaries) avg_salary
FROM employees e
JOIN salaries s
ON e.emp_no = s.emp_no
ORDER BY e.emp_no;

-- Returns the employee number and average salary of each employee
SELECT emp_no, ROUND(AVG(salary), 2) AS emp_avg_salary
FROM salaries
GROUP BY emp_no
ORDER BY emp_no;



-- 6.2: Find the difference between an employee's average salary
-- and the average salary of all employees

SELECT 
    e.emp_no,
    e.first_name,
    e.last_name,
    ROUND(AVG(s.salary), 2) AS emp_avg_salary,
    ROUND(
        AVG(s.salary) - (SELECT AVG(salary) FROM salaries),
        2
    ) AS salary_diff
FROM 
    employees e
JOIN 
    salaries s ON e.emp_no = s.emp_no
GROUP BY 
    e.emp_no, e.first_name, e.last_name
ORDER BY 
    emp_no;
-- Exercise 6.3: Find the difference between the maximum salary of employees
-- in the Finance or HR department and the maximum salary of all employees

SELECT e.emp_no, e.first_name, e.last_name, a.emp_max_salary,
(SELECT MAX(salary) max_salary FROM salaries), 
(SELECT MAX(salary) max_salary FROM salaries) - a.emp_max_salary salary_diff
FROM employees e
JOIN (SELECT s.emp_no, MAX(salary) AS emp_max_salary
				   FROM salaries s
				   GROUP BY s.emp_no
				   ORDER BY s.emp_no) a
ON e.emp_no = a.emp_no
WHERE e.emp_no IN (SELECT emp_no FROM dept_emp WHERE dept_no IN ('d002', 'd003'))
ORDER BY emp_no;




-- 7.1 Retrieve the salary that occurred the most
 
-- Returns a list of the count of salaries
SELECT salary, COUNT(*)
FROM salaries
GROUP BY salary 
order by count desc ;




--7.2: Find the average salary excluding the highest and
-- the lowest salaries

-- Returns the average salary of all employees
SELECT ROUND(AVG(salary), 2) avg_salary
FROM salaries
where salary not in((select max(salary) from salaries),(Select min(salary) from salaries))

-- 7.3: Retrieve a list of customers id, name that has
-- bought the most from the store

-- Returns a list of customer counts
SELECT customer_id, COUNT(*) AS cust_count
FROM sales
GROUP BY customer_id

HAVING 
    COUNT(*) = (
        SELECT MAX(cust_count)
        FROM (
            SELECT customer_id, COUNT(*) AS cust_count
            FROM sales
            GROUP BY customer_id
        ) AS sub
    );
	 


-- 7.4: Retrieve a list of the customer name and segment
-- of those customers that bought the most from the store and
-- had the highest total sales

-- Returns a list of customer counts and total sales
SELECT customer_id, COUNT(*) AS cust_count, SUM(sales) total_sales
FROM sales
GROUP BY customer_id
ORDER BY total_sales DESC, cust_count DESC;

-- 
Select * from sales

-- Top by order count
SELECT 
    c.customer_name,
    c.segment,
    COUNT(*) AS order_count,
    Round(SUM(s.sales),2) AS total_sales,
    'Most Orders' AS category
FROM 
    sales s
JOIN 
    customer c ON s.customer_id = c.customer_id
GROUP BY 
    c.customer_id, c.customer_name, c.segment
HAVING 
    COUNT(*) = (
        SELECT MAX(order_count) 
        FROM (
            SELECT customer_id, COUNT(*) AS order_count
            FROM sales
            GROUP BY customer_id
        ) AS sub_orders
    )

UNION

-- Top by total sales
SELECT 
    c.customer_name,
    c.segment,
    COUNT(*) AS order_count,
    Round(SUM(s.sales),2) AS total_sales,
    'Highest Sales' AS category
FROM 
    sales s
JOIN 
    customer c ON s.customer_id = c.customer_id
GROUP BY 
    c.customer_id, c.customer_name, c.segment
HAVING 
    SUM(s.sales) = (
        SELECT MAX(total_sales) 
        FROM (
            SELECT customer_id, Round(SUM(sales),2) AS total_sales
            FROM sales
            GROUP BY customer_id
        ) AS sub_sales
    );



