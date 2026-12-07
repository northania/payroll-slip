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
);

-- Insert data Employee
INSERT INTO Employee (Employee_ID, Employee_Name, Department, Grade, Pay_Scale_Code, Tax_Status, Bank_Name, Bank_Account) VALUES
('EMP - 2041', 'Agus Firmansyah', 'Operations', 'G5', 'PS-5A', 'TK/0', 'Bank Arta Nusa', '****3108'),
('EMP - 1187', 'Rina Wulandari', 'Warehouse', 'G5', 'PS-5A', 'TK/0', 'Bank Arta Nusa', '****7725'),
('EMP - 0930', 'Dian Permata', 'Finance', 'G5', 'PS-5B', 'TK/0', 'Bank Arta Nusa', '****0562'),
('EMP - 3012', 'Chen Yan Zhou', 'IT', 'G6', 'PS-6A', 'K/1', 'Bank Arta Nusa', '****4419'),
('EMP - 3045', 'Flora Shang', 'HR', 'G4', 'PS-4A', 'TK/1', 'Bank Arta Nusa', '****8821'),
('EMP - 3078', 'Sean Wijaya', 'Operations', 'G4', 'PS-4B', 'K/0', 'Bank Arta Nusa', '****1904'),
('EMP - 0970', 'Luke Luan', 'Marketing', 'G6', 'PS-6A', 'TK/1', 'Bank Arta Nusa', '****6630'),
('EMP - 1198', 'Marcella Kavira', 'Warehouse', 'G4', 'PS-4B', 'K/1', 'Bank Arta Nusa', '****5512');

-- Insert data Salary_Component
INSERT INTO Salary_Component (Component_Code, Component_Name, Type, Taxable, Basis) VALUES
('E01', 'Base salary', 'Earning', 'Yes', 'Pay scale'),
('E02', 'Position allowance', 'Earning', 'Yes', 'Grade'),
('E03', 'Transport allowance', 'Earning', 'Yes', 'Fixed'),
('E04', 'Overtime', 'Earning', 'Yes', 'Hours x 65000'),
('E05', 'Night-shift allowance', 'Earning', 'Yes', 'Shifts x 50000'),
('D01', 'BPJS Kesehatan (employee)', 'Deduction', '-', '1% of base'),
('D02', 'BPJS TK - JHT (employee)', 'Deduction', '-', '2% of base'),
('D03', 'BPJS TK - JP (employee)', 'Deduction', '-', '1% of base'),
('D04', 'PPh 21', 'Deduction', '-', 'TER % of gross');

-- Insert data Payroll_Slip
INSERT INTO Payroll_Slip (Slip_No, Period, Pay_Date, Employee_ID, Gross, Deductions, Take_Home_Pay) VALUES
('PAY - 2610 - 2041', 'October 2026', '2026-10-25', 'EMP - 2041', 10530000, 536925, 9993075),
('PAY - 2610 - 1187', 'October 2026', '2026-10-25', 'EMP - 1187', 10350000, 507000, 9843000),
('PAY - 2610 - 0930', 'October 2026', '2026-10-25', 'EMP - 0930', 10450000, 563125, 9886875),
('PAY - 2610 - 3012', 'October 2026', '2026-10-25', 'EMP - 3012', 13470000, 738750, 12731250),
('PAY - 2610 - 3045', 'October 2026', '2026-10-25', 'EMP - 3045', 7750000, 317500, 7432500),
('PAY - 2610 - 3078', 'October 2026', '2026-10-25', 'EMP - 3078', 7700000, 309000, 7391000),
('PAY - 2610 - 0970', 'October 2026', '2026-10-25', 'EMP - 0970', 13250000, 710125, 12539875),
('PAY - 2610 - 1198', 'October 2026', '2026-10-25', 'EMP - 1198', 7650000, 308500, 7341500);

-- Insert data Payroll_Slip_Detail
INSERT INTO Payroll_Slip_Detail (Slip_No, Component_Code, Quantity, Amount) VALUES
('PAY - 2610 - 2041', 'E01', NULL, 7500000),
('PAY - 2610 - 2041', 'E02', NULL, 1500000),
('PAY - 2610 - 2041', 'E03', NULL, 750000),
('PAY - 2610 - 2041', 'E04', 12, 780000),
('PAY - 2610 - 2041', 'D01', NULL, 75000),
('PAY - 2610 - 2041', 'D02', NULL, 150000),
('PAY - 2610 - 2041', 'D03', NULL, 75000),
('PAY - 2610 - 2041', 'D04', NULL, 236925),
('PAY - 2610 - 1187', 'E01', NULL, 7500000),
('PAY - 2610 - 1187', 'E02', NULL, 1500000),
('PAY - 2610 - 1187', 'E03', NULL, 750000),
('PAY - 2610 - 1187', 'E05', 12, 600000),
('PAY - 2610 - 1187', 'D01', NULL, 75000),
('PAY - 2610 - 1187', 'D02', NULL, 150000),
('PAY - 2610 - 1187', 'D03', NULL, 75000),
('PAY - 2610 - 1187', 'D04', NULL, 207000),
('PAY - 2610 - 0930', 'E01', NULL, 8200000),
('PAY - 2610 - 0930', 'E02', NULL, 1500000),
('PAY - 2610 - 0930', 'E03', NULL, 750000),
('PAY - 2610 - 0930', 'D01', NULL, 82000),
('PAY - 2610 - 0930', 'D02', NULL, 164000),
('PAY - 2610 - 0930', 'D03', NULL, 82000),
('PAY - 2610 - 0930', 'D04', NULL, 235125),
('PAY - 2610 - 3012', 'E01', NULL, 10000000),
('PAY - 2610 - 3012', 'E02', NULL, 2200000),
('PAY - 2610 - 3012', 'E03', NULL, 750000),
('PAY - 2610 - 3012', 'E04', 8, 520000),
('PAY - 2610 - 3012', 'D01', NULL, 100000),
('PAY - 2610 - 3012', 'D02', NULL, 200000),
('PAY - 2610 - 3012', 'D03', NULL, 100000),
('PAY - 2610 - 3012', 'D04', NULL, 338750),
('PAY - 2610 - 3045', 'E01', NULL, 6000000),
('PAY - 2610 - 3045', 'E02', NULL, 1000000),
('PAY - 2610 - 3045', 'E03', NULL, 750000),
('PAY - 2610 - 3045', 'D01', NULL, 60000),
('PAY - 2610 - 3045', 'D02', NULL, 120000),
('PAY - 2610 - 3045', 'D03', NULL, 60000),
('PAY - 2610 - 3045', 'D04', NULL, 77500),
('PAY - 2610 - 3078', 'E01', NULL, 5800000),
('PAY - 2610 - 3078', 'E02', NULL, 1000000),
('PAY - 2610 - 3078', 'E03', NULL, 750000),
('PAY - 2610 - 3078', 'E04', 3, 195000),
('PAY - 2610 - 3078', 'D01', NULL, 58000),
('PAY - 2610 - 3078', 'D02', NULL, 116000),
('PAY - 2610 - 3078', 'D03', NULL, 58000),
('PAY - 2610 - 3078', 'D04', NULL, 77000),
('PAY - 2610 - 0970', 'E01', NULL, 10300000),
('PAY - 2610 - 0970', 'E02', NULL, 2200000),
('PAY - 2610 - 0970', 'E03', NULL, 750000),
('PAY - 2610 - 0970', 'D01', NULL, 103000),
('PAY - 2610 - 0970', 'D02', NULL, 206000),
('PAY - 2610 - 0970', 'D03', NULL, 103000),
('PAY - 2610 - 0970', 'D04', NULL, 298125),
('PAY - 2610 - 1198', 'E01', NULL, 5800000),
('PAY - 2610 - 1198', 'E02', NULL, 1000000),
('PAY - 2610 - 1198', 'E03', NULL, 750000),
('PAY - 2610 - 1198', 'E05', 2, 100000),
('PAY - 2610 - 1198', 'D01', NULL, 58000),
('PAY - 2610 - 1198', 'D02', NULL, 116000),
('PAY - 2610 - 1198', 'D03', NULL, 58000),
('PAY - 2610 - 1198', 'D04', NULL, 76500);
