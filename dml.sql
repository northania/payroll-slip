USE PayrollSlip;

-- 1. Payroll summary for every employee, highest take-home pay first
SELECT e.Employee_ID, e.Employee_Name, e.Department, e.Grade,
       p.Slip_No, p.Period, p.Gross, p.Deductions, p.Take_Home_Pay
FROM Employee e
JOIN Payroll_Slip p ON p.Employee_ID = e.Employee_ID
ORDER BY p.Take_Home_Pay DESC;

-- 2. Full payslip of one employee (Agus Firmansyah), line by line
SELECT p.Slip_No, e.Employee_Name, p.Period, p.Pay_Date,
       c.Component_Code, c.Component_Name, c.Type, d.Quantity, d.Amount
FROM Payroll_Slip p
JOIN Employee e            ON e.Employee_ID = p.Employee_ID
JOIN Payroll_Slip_Detail d ON d.Slip_No = p.Slip_No
JOIN Salary_Component c    ON c.Component_Code = d.Component_Code
WHERE e.Employee_Name = 'Agus Firmansyah'
ORDER BY c.Type DESC, c.Component_Code;

-- 3. Payroll cost per department
SELECT e.Department,
       COUNT(*)             AS Total_Employees,
       SUM(p.Gross)         AS Total_Gross,
       SUM(p.Deductions)    AS Total_Deductions,
       SUM(p.Take_Home_Pay) AS Total_Take_Home_Pay,
       AVG(p.Take_Home_Pay) AS Avg_Take_Home_Pay
FROM Employee e
JOIN Payroll_Slip p ON p.Employee_ID = e.Employee_ID
GROUP BY e.Department
ORDER BY Total_Gross DESC;

-- 4. Employees whose take-home pay is above the company average
SELECT e.Employee_Name, e.Department, p.Take_Home_Pay
FROM Employee e
JOIN Payroll_Slip p ON p.Employee_ID = e.Employee_ID
WHERE p.Take_Home_Pay > (SELECT AVG(Take_Home_Pay) FROM Payroll_Slip)
ORDER BY p.Take_Home_Pay DESC;

-- 5. Employees who earned overtime or night-shift pay
SELECT e.Employee_Name, e.Department, c.Component_Name,
       d.Quantity AS Hours_Or_Shifts, d.Amount
FROM Payroll_Slip_Detail d
JOIN Salary_Component c ON c.Component_Code = d.Component_Code
JOIN Payroll_Slip p     ON p.Slip_No = d.Slip_No
JOIN Employee e         ON e.Employee_ID = p.Employee_ID
WHERE d.Component_Code IN ('E04', 'E05')
ORDER BY d.Amount DESC;

-- 6. Employees with no variable pay at all (no overtime and no night shift)
SELECT e.Employee_Name, e.Department, e.Grade
FROM Employee e
JOIN Payroll_Slip p ON p.Employee_ID = e.Employee_ID
WHERE NOT EXISTS (
    SELECT 1 FROM Payroll_Slip_Detail d
    WHERE d.Slip_No = p.Slip_No
      AND d.Component_Code IN ('E04', 'E05')
);

-- 7. Total paid per salary component (components never used still show as 0)
SELECT c.Component_Code, c.Component_Name, c.Type,
       COUNT(d.Slip_No)           AS Times_Used,
       COALESCE(SUM(d.Amount), 0) AS Total_Amount
FROM Salary_Component c
LEFT JOIN Payroll_Slip_Detail d ON d.Component_Code = c.Component_Code
GROUP BY c.Component_Code, c.Component_Name, c.Type
ORDER BY c.Type DESC, c.Component_Code;

-- 8. Check slip header totals against the sum of its detail lines
SELECT p.Slip_No,
       p.Gross,
       SUM(CASE WHEN c.Type = 'Earning'   THEN d.Amount ELSE 0 END) AS Detail_Earnings,
       p.Deductions,
       SUM(CASE WHEN c.Type = 'Deduction' THEN d.Amount ELSE 0 END) AS Detail_Deductions,
       CASE WHEN p.Gross      = SUM(CASE WHEN c.Type = 'Earning'   THEN d.Amount ELSE 0 END)
             AND p.Deductions = SUM(CASE WHEN c.Type = 'Deduction' THEN d.Amount ELSE 0 END)
             AND p.Take_Home_Pay = p.Gross - p.Deductions
            THEN 'Match' ELSE 'Mismatch' END AS Status
FROM Payroll_Slip p
JOIN Payroll_Slip_Detail d ON d.Slip_No = p.Slip_No
JOIN Salary_Component c    ON c.Component_Code = d.Component_Code
GROUP BY p.Slip_No, p.Gross, p.Deductions, p.Take_Home_Pay;

-- 9. PPh 21 tax paid per employee and its effective rate against gross
SELECT e.Employee_Name, e.Tax_Status, p.Gross,
       d.Amount AS PPh21,
       ROUND(d.Amount * 100.0 / p.Gross, 2) AS Effective_Rate_Pct
FROM Employee e
JOIN Payroll_Slip p        ON p.Employee_ID = e.Employee_ID
JOIN Payroll_Slip_Detail d ON d.Slip_No = p.Slip_No
WHERE d.Component_Code = 'D04'
ORDER BY Effective_Rate_Pct DESC;
