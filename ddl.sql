CREATE TABLE MsDepartment (
    DeptID      CHAR(4)      NOT NULL,
    DeptName    VARCHAR(50)  NOT NULL,
    CONSTRAINT PK_MsDepartment PRIMARY KEY (DeptID),
    CONSTRAINT UQ_MsDepartment_Name UNIQUE (DeptName)
);

-- Aturan bisnis 3: grade menentukan tunjangan jabatan
CREATE TABLE MsGrade (
    Grade             CHAR(2)        NOT NULL,
    PositionAllowance DECIMAL(15,2)  NOT NULL,
    CONSTRAINT PK_MsGrade PRIMARY KEY (Grade),
    CONSTRAINT CK_MsGrade_Allowance CHECK (PositionAllowance >= 0)
);

-- Aturan bisnis 4: kode komponen menentukan nama, tipe, dan status pajak
CREATE TABLE MsComponent (
    CompID     CHAR(3)      NOT NULL,
    CompName   VARCHAR(50)  NOT NULL,
    CompType   VARCHAR(9)   NOT NULL,
    IsTaxable  VARCHAR(3)   NOT NULL,
    CONSTRAINT PK_MsComponent PRIMARY KEY (CompID),
    CONSTRAINT CK_MsComponent_Type    CHECK (CompType IN ('Earning', 'Deduction')),
    CONSTRAINT CK_MsComponent_Taxable CHECK (IsTaxable IN ('Yes', 'No'))
);

-- Aturan bisnis 2 dan 3: satu pay-scale milik tepat satu grade, dan menentukan gaji pokok
CREATE TABLE MsPayScale (
    PayScaleCode  VARCHAR(5)     NOT NULL,
    Grade         CHAR(2)        NOT NULL,
    BaseSalary    DECIMAL(15,2)  NOT NULL,
    CONSTRAINT PK_MsPayScale PRIMARY KEY (PayScaleCode),
    CONSTRAINT FK_MsPayScale_Grade FOREIGN KEY (Grade) REFERENCES MsGrade (Grade),
    CONSTRAINT CK_MsPayScale_Base CHECK (BaseSalary > 0)
);

-- Hasil dekomposisi BCNF dari MsDeptGradePay (Grade diambil dari MsPayScale).
-- Aturan bisnis 1 (Dept, Grade) -> PayScaleCode tidak lagi dijaga PK, sehingga perlu dicek lewat query validasi (Analisis 4b) atau trigger.
CREATE TABLE MsDeptPayScale (
    DeptID        CHAR(4)     NOT NULL,
    PayScaleCode  VARCHAR(5)  NOT NULL,
    CONSTRAINT PK_MsDeptPayScale PRIMARY KEY (DeptID, PayScaleCode),
    CONSTRAINT FK_MsDeptPayScale_Dept     FOREIGN KEY (DeptID)       REFERENCES MsDepartment (DeptID),
    CONSTRAINT FK_MsDeptPayScale_PayScale FOREIGN KEY (PayScaleCode) REFERENCES MsPayScale (PayScaleCode)
);

CREATE TABLE MsEmployee (
    EmployeeID    CHAR(8)      NOT NULL,
    EmployeeName  VARCHAR(100) NOT NULL,
    DeptID        CHAR(4)      NOT NULL,
    Grade         CHAR(2)      NOT NULL,
    TaxStatus     VARCHAR(4)   NOT NULL,
    BankName      VARCHAR(50)  NOT NULL,
    AccountNo     VARCHAR(20)  NOT NULL,
    CONSTRAINT PK_MsEmployee PRIMARY KEY (EmployeeID),
    CONSTRAINT FK_MsEmployee_Dept  FOREIGN KEY (DeptID) REFERENCES MsDepartment (DeptID),
    CONSTRAINT FK_MsEmployee_Grade FOREIGN KEY (Grade)  REFERENCES MsGrade (Grade)
);

CREATE TABLE TrPayrollHeader (
    SlipID      CHAR(13)  NOT NULL,
    EmployeeID  CHAR(8)   NOT NULL,
    Period      DATE      NOT NULL,   -- tanggal 1 bulan periode, mis. 2026-10-01 = October 2026
    PayDate     DATE      NOT NULL,
    CONSTRAINT PK_TrPayrollHeader PRIMARY KEY (SlipID),
    CONSTRAINT FK_TrPayrollHeader_Emp FOREIGN KEY (EmployeeID) REFERENCES MsEmployee (EmployeeID),
    CONSTRAINT UQ_TrPayrollHeader_EmpPeriod UNIQUE (EmployeeID, Period)
);

-- Amount adalah nilai historis saat slip diterbitkan (snapshot), bukan salinan wajib dari MsPayScale / MsGrade.
CREATE TABLE TrPayrollDetail (
    SlipID  CHAR(13)       NOT NULL,
    CompID  CHAR(3)        NOT NULL,
    Basis   VARCHAR(50)    NOT NULL,
    Amount  DECIMAL(15,2)  NOT NULL,
    CONSTRAINT PK_TrPayrollDetail PRIMARY KEY (SlipID, CompID),
    CONSTRAINT FK_TrPayrollDetail_Slip FOREIGN KEY (SlipID) REFERENCES TrPayrollHeader (SlipID),
    CONSTRAINT FK_TrPayrollDetail_Comp FOREIGN KEY (CompID) REFERENCES MsComponent (CompID),
    CONSTRAINT CK_TrPayrollDetail_Amount CHECK (Amount >= 0)
);

INSERT INTO MsDepartment (DeptID, DeptName) VALUES
('D001', 'Operations'),
('D002', 'Warehouse'),
('D003', 'Finance'),
('D004', 'IT'),
('D005', 'HR');

INSERT INTO MsGrade (Grade, PositionAllowance) VALUES
('G4', 1000000),
('G5', 1500000),
('G6', 2250000);

INSERT INTO MsComponent (CompID, CompName, CompType, IsTaxable) VALUES
('E01', 'Base salary',               'Earning',   'Yes'),
('E02', 'Position allowance',        'Earning',   'Yes'),
('E03', 'Transport allowance',       'Earning',   'Yes'),
('E04', 'Overtime',                  'Earning',   'Yes'),
('E05', 'Night-shift allowance',     'Earning',   'Yes'),
('D01', 'BPJS Kesehatan (employee)', 'Deduction', 'No'),
('D02', 'BPJS TK - JHT (employee)',  'Deduction', 'No'),
('D03', 'BPJS TK - JP (employee)',   'Deduction', 'No'),
('D04', 'PPh 21',                    'Deduction', 'No');

INSERT INTO MsPayScale (PayScaleCode, Grade, BaseSalary) VALUES
('PS-4A', 'G4',  5800000),
('PS-5A', 'G5',  7500000),
('PS-5B', 'G5',  8200000),
('PS-6A', 'G6', 11800000);

INSERT INTO MsDeptPayScale (DeptID, PayScaleCode) VALUES
('D001', 'PS-5A'),
('D002', 'PS-5A'),
('D003', 'PS-5B'),
('D004', 'PS-6A'),
('D005', 'PS-4A');

INSERT INTO MsEmployee (EmployeeID, EmployeeName, DeptID, Grade, TaxStatus, BankName, AccountNo) VALUES
('EMP-2041', 'Agus Firmansyah', 'D001', 'G5', 'TK/0', 'Bank Arta Nusa', '****3108'),
('EMP-1187', 'Rina Wulandari',  'D002', 'G5', 'TK/0', 'Bank Arta Nusa', '****7725'),
('EMP-0930', 'Dian Permata',    'D003', 'G5', 'TK/0', 'Bank Arta Nusa', '****0562'),
('EMP-3012', 'Chen Yan Zhou',   'D004', 'G6', 'K/1',  'Bank Arta Nusa', '****4419'),
('EMP-3045', 'Flora Shang',     'D005', 'G4', 'TK/1', 'Bank Arta Nusa', '****8821');

INSERT INTO TrPayrollHeader (SlipID, EmployeeID, Period, PayDate) VALUES
('PAY-2610-2041', 'EMP-2041', '2026-10-01', '2026-10-25'),
('PAY-2610-1187', 'EMP-1187', '2026-10-01', '2026-10-25'),
('PAY-2610-0930', 'EMP-0930', '2026-10-01', '2026-10-25'),
('PAY-2610-3012', 'EMP-3012', '2026-10-01', '2026-10-25'),
('PAY-2610-3045', 'EMP-3045', '2026-10-01', '2026-10-25');

INSERT INTO TrPayrollDetail (SlipID, CompID, Basis, Amount) VALUES
-- Agus Firmansyah (sesuai Copy A)
('PAY-2610-2041', 'E01', 'PS-5A',              7500000),
('PAY-2610-2041', 'E02', 'Grade G5',           1500000),
('PAY-2610-2041', 'E03', 'Fixed',               750000),
('PAY-2610-2041', 'E04', '12 h x 65,000',       780000),
('PAY-2610-2041', 'D01', '1% of base',           75000),
('PAY-2610-2041', 'D02', '2% of base',          150000),
('PAY-2610-2041', 'D03', '1% of base',           75000),
('PAY-2610-2041', 'D04', 'TER 2.25% of gross',  236925),
-- Rina Wulandari (sesuai Copy B)
('PAY-2610-1187', 'E01', 'PS-5A',              7500000),
('PAY-2610-1187', 'E02', 'Grade G5',           1500000),
('PAY-2610-1187', 'E03', 'Fixed',               750000),
('PAY-2610-1187', 'E05', '12 shifts x 50,000',  600000),
('PAY-2610-1187', 'D01', '1% of base',           75000),
('PAY-2610-1187', 'D02', '2% of base',          150000),
('PAY-2610-1187', 'D03', '1% of base',           75000),
('PAY-2610-1187', 'D04', 'TER 2% of gross',     207000),
-- Dian Permata (sesuai Copy C)
('PAY-2610-0930', 'E01', 'PS-5B',              8200000),
('PAY-2610-0930', 'E02', 'Grade G5',           1500000),
('PAY-2610-0930', 'E03', 'Fixed',               750000),
('PAY-2610-0930', 'D01', '1% of base',           82000),
('PAY-2610-0930', 'D02', '2% of base',          164000),
('PAY-2610-0930', 'D03', '1% of base',           82000),
('PAY-2610-0930', 'D04', 'TER 2.25% of gross',  235125),
-- Chen Yan Zhou (potongan dihitung ulang dari base 11.800.000, gross 15.320.000)
('PAY-2610-3012', 'E01', 'PS-6A',             11800000),
('PAY-2610-3012', 'E02', 'Grade G6',           2250000),
('PAY-2610-3012', 'E03', 'Fixed',               750000),
('PAY-2610-3012', 'E04', '8 h x 65,000',        520000),
('PAY-2610-3012', 'D01', '1% of base',          118000),
('PAY-2610-3012', 'D02', '2% of base',          236000),
('PAY-2610-3012', 'D03', '1% of base',          118000),
('PAY-2610-3012', 'D04', 'TER 2.25% of gross',  344700),
-- Flora Shang (potongan dihitung ulang dari base 5.800.000, gross 7.550.000)
('PAY-2610-3045', 'E01', 'PS-4A',              5800000),
('PAY-2610-3045', 'E02', 'Grade G4',           1000000),
('PAY-2610-3045', 'E03', 'Fixed',               750000),
('PAY-2610-3045', 'D01', '1% of base',           58000),
('PAY-2610-3045', 'D02', '2% of base',          116000),
('PAY-2610-3045', 'D03', '1% of base',           58000),
('PAY-2610-3045', 'D04', 'TER 1% of gross',      75500);