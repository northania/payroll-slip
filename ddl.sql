CREATE DATABASE PayrollSlip;
USE PayrollSlip;

-- Employee
CREATE TABLE Employee (
    Employee_ID VARCHAR(15) PRIMARY KEY,
    Employee_Name VARCHAR(100) NOT NULL,
    Department VARCHAR(50) NOT NULL,
    Grade VARCHAR(10) NOT NULL,
    Pay_Scale_Code VARCHAR(10) NOT NULL,
    Tax_Status VARCHAR(10) NOT NULL,
    Bank_Name VARCHAR(50) NOT NULL,
    Bank_Account VARCHAR(25) NOT NULL
);

-- Salary_Component
CREATE TABLE Salary_Component (
    Component_Code VARCHAR(10) PRIMARY KEY,
    Component_Name VARCHAR(100) NOT NULL,
    Type VARCHAR(20) NOT NULL,
    Taxable VARCHAR(10) NOT NULL,
    Basis VARCHAR(100) NOT NULL
);

-- Payroll_Slip
CREATE TABLE Payroll_Slip (
    Slip_No VARCHAR(20) PRIMARY KEY,
    Period VARCHAR(20) NOT NULL,
    Pay_Date DATE NOT NULL,
    Employee_ID VARCHAR(15) NOT NULL,
    Gross DECIMAL(15, 2) NOT NULL,
    Deductions DECIMAL(15, 2) NOT NULL,
    Take_Home_Pay DECIMAL(15, 2) NOT NULL,
    CONSTRAINT fk_payroll_employee 
        FOREIGN KEY (Employee_ID) REFERENCES Employee(Employee_ID)
);

-- Payroll_Slip_Detail
CREATE TABLE Payroll_Slip_Detail (
    Slip_No VARCHAR(20),
    Component_Code VARCHAR(10),
    Quantity INT NULL,
    Amount DECIMAL(15, 2) NOT NULL,
    PRIMARY KEY (Slip_No, Component_Code),
    CONSTRAINT fk_detail_slip 
        FOREIGN KEY (Slip_No) REFERENCES Payroll_Slip(Slip_No),
    CONSTRAINT fk_detail_component 
        FOREIGN KEY (Component_Code) REFERENCES Salary_Component(Component_Code)
)