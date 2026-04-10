-- Assignment 3 – SQL Queries
-- Tables used:
--   EmployeeSalary  (EmpId, Project, Salary, Variable)
--   EmployeeDetails (EmpId, FullName, ManagerId, DateOfJoining, City)


-- -----------------------------------------------------------------------
-- A. Total salary per employee (Salary + Variable)
-- -----------------------------------------------------------------------
-- Variable for EmpId 421 is 0, so their total is just their base salary.
-- Using COALESCE just in case Variable ever comes in as NULL rather than 0
-- in future data — avoids the whole expression going NULL.

SELECT
    ed.EmpId,
    ed.FullName,
    es.Salary,
    es.Variable,
    (es.Salary + COALESCE(es.Variable, 0)) AS TotalSalary
FROM EmployeeDetails ed
JOIN EmployeeSalary es ON ed.EmpId = es.EmpId
ORDER BY ed.EmpId;


-- -----------------------------------------------------------------------
-- B. Employee names with salary between 5000 and 10000 (inclusive)
-- -----------------------------------------------------------------------
-- BETWEEN is inclusive on both ends in SQL, so this covers 5000 and 10000.
-- Only EmpId 121 (John Snow, salary 8000) and 321 (Walter White, salary 10000)
-- qualify. EmpId 421 has salary 12000 so that one doesn't make the cut.

SELECT
    ed.FullName,
    es.Salary
FROM EmployeeDetails ed
JOIN EmployeeSalary es ON ed.EmpId = es.EmpId
WHERE es.Salary BETWEEN 5000 AND 10000
ORDER BY es.Salary;


-- -----------------------------------------------------------------------
-- C. All employee names with their salary — include employees with no salary record
-- -----------------------------------------------------------------------
-- LEFT JOIN from EmployeeDetails ensures we get every employee even if there's
-- no matching row in EmployeeSalary. If someone exists in EmployeeDetails but
-- not in EmployeeSalary, their Salary and Variable columns will show as NULL.
-- With the current dataset all three employees have salary records, but this
-- query stays correct even if that changes.

SELECT
    ed.EmpId,
    ed.FullName,
    es.Salary,
    es.Variable
FROM EmployeeDetails ed
LEFT JOIN EmployeeSalary es ON ed.EmpId = es.EmpId
ORDER BY ed.EmpId;
