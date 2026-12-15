CREATE VIEW vw_PayrollSummary AS
SELECT  h.SlipID,
        h.Period,
        e.EmployeeID,
        e.EmployeeName,
        d.DeptName,
        e.Grade,
        SUM(CASE WHEN c.CompType = 'Earning'   THEN dt.Amount ELSE 0 END) AS GrossPay,
        SUM(CASE WHEN c.CompType = 'Deduction' THEN dt.Amount ELSE 0 END) AS TotalDeduction,
        SUM(CASE WHEN c.CompType = 'Earning'   THEN dt.Amount ELSE -dt.Amount END) AS TakeHomePay
FROM    TrPayrollHeader h
JOIN    MsEmployee      e  ON e.EmployeeID = h.EmployeeID
JOIN    MsDepartment    d  ON d.DeptID     = e.DeptID
JOIN    TrPayrollDetail dt ON dt.SlipID    = h.SlipID
JOIN    MsComponent     c  ON c.CompID     = dt.CompID
GROUP BY h.SlipID, h.Period, e.EmployeeID, e.EmployeeName, d.DeptName, e.Grade;

-- TakeHomePay per slip
SELECT SlipID, EmployeeName, DeptName, GrossPay, TotalDeduction, TakeHomePay
FROM   vw_PayrollSummary
ORDER BY TakeHomePay DESC;

-- Analisis 1: Beban gaji per grade pada periode Oktober 2026
-- Total gross (biaya perusahaan), rata-rata, serta take-home pay terendah dan tertinggi.
-- Di G5 terlihat selisih antar karyawan dengan grade sama (pay-scale, lembur, shift malam).
SELECT  Grade,
        COUNT(*)          AS JumlahKaryawan,
        SUM(GrossPay)     AS TotalGross,
        AVG(TakeHomePay)  AS RataRataTakeHome,
        MIN(TakeHomePay)  AS TakeHomeTerendah,
        MAX(TakeHomePay)  AS TakeHomeTertinggi
FROM    vw_PayrollSummary
WHERE   Period = '2026-10-01'
GROUP BY Grade
ORDER BY Grade;

-- Analisis 2: Rekap per komponen gaji
-- Berapa karyawan yang menerima/terkena tiap komponen dan berapa totalnya,
-- termasuk komponen yang belum dipakai sama sekali (LEFT JOIN).
SELECT  c.CompID,
        c.CompName,
        c.CompType,
        COUNT(dt.SlipID)            AS JumlahSlip,
        COALESCE(SUM(dt.Amount), 0) AS TotalAmount
FROM    MsComponent c
LEFT JOIN TrPayrollDetail dt ON dt.CompID = c.CompID
GROUP BY c.CompID, c.CompName, c.CompType
ORDER BY c.CompType DESC, c.CompID;

-- Analisis 3: Persentase potongan terhadap gross dan peringkat take-home pay
-- Menunjukkan seberapa besar porsi gaji yang terpotong BPJS dan PPh 21.
SELECT  EmployeeName,
        Grade,
        GrossPay,
        TotalDeduction,
        ROUND(TotalDeduction * 100.0 / GrossPay, 2)  AS PersenPotongan,
        TakeHomePay,
        RANK() OVER (ORDER BY TakeHomePay DESC)       AS PeringkatTakeHome
FROM    vw_PayrollSummary
ORDER BY PeringkatTakeHome;

-- Analisis 4a: Audit konsistensi slip terhadap master
-- Mencari slip yang Amount gaji pokok (E01) atau tunjangan jabatan (E02)-nya
-- berbeda dari tarif di MsPayScale / MsGrade. Hasil kosong = semua konsisten.
SELECT  h.SlipID,
        e.EmployeeName,
        dt.CompID,
        dt.Amount AS AmountDiSlip,
        CASE dt.CompID WHEN 'E01' THEN ps.BaseSalary ELSE g.PositionAllowance END AS TarifMaster
FROM    TrPayrollHeader h
JOIN    MsEmployee      e   ON e.EmployeeID  = h.EmployeeID
JOIN    MsGrade         g   ON g.Grade       = e.Grade
JOIN    MsDeptPayScale  dps ON dps.DeptID    = e.DeptID
JOIN    MsPayScale      ps  ON ps.PayScaleCode = dps.PayScaleCode AND ps.Grade = e.Grade
JOIN    TrPayrollDetail dt  ON dt.SlipID     = h.SlipID AND dt.CompID IN ('E01', 'E02')
WHERE   (dt.CompID = 'E01' AND dt.Amount <> ps.BaseSalary)
   OR   (dt.CompID = 'E02' AND dt.Amount <> g.PositionAllowance);

-- Analisis 4b: Validasi aturan bisnis 1 setelah BCNF
-- Satu pasangan departemen-grade hanya boleh punya satu pay-scale.
-- Karena tidak dijaga PK di MsDeptPayScale, dicek dengan query ini. Hasil kosong = aman.
SELECT  dps.DeptID,
        ps.Grade,
        COUNT(*) AS JumlahPayScale
FROM    MsDeptPayScale dps
JOIN    MsPayScale     ps ON ps.PayScaleCode = dps.PayScaleCode
GROUP BY dps.DeptID, ps.Grade
HAVING  COUNT(*) > 1;
