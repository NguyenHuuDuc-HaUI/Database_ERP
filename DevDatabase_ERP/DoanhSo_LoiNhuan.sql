--------------------BÀI 3--------------------
--Cho sẵn dữ liệu như sau:

SET NOCOUNT ON;
IF OBJECT_ID('TempDb..#DMBP') IS NOT NULL DROP TABLE #DMBP;
CREATE TABLE #DMBP (Ma VARCHAR(16), Ten VARCHAR(32));

IF OBJECT_ID('TempDb..#DMNV') IS NOT NULL DROP TABLE #DMNV
CREATE TABLE #DMNV (Ma VARCHAR(16), Ten VARCHAR(32), Ma_Bp VARCHAR(16));

IF OBJECT_ID('TempDb..#ChungTu') IS NOT NULL DROP TABLE #ChungTu
CREATE TABLE #ChungTu (So_Ct VARCHAR(10), Dien_Giai VARCHAR(32), Ma_Nv VARCHAR(16), Tien NUMERIC(18,0));

DECLARE @_i NUMERIC(18,0), @_RandomMa INT, @_RandomValue NUMERIC(18,0),
            @_Ma_Bp VARCHAR(16), @_Ma_Nv VARCHAR(16)

SET @_i = 0
WHILE @_i <=10
BEGIN
      INSERT INTO #DMBP(Ma, Ten)
            VALUES('Ma_Bp' + CAST(@_i AS CHAR(2)), 'Ten bo phan ' + CAST(@_i AS CHAR(2)))

      SET @_RandomMa = RAND()*10
      IF @_RandomMa = 10 SET @_RandomMa = 0
      SET @_Ma_Bp = 'Ma_Bp' + CAST(@_RandomMa AS CHAR(1))

      INSERT INTO #DMNV(Ma, Ten, Ma_Bp)
            VALUES('Ma_Nv' + CAST(@_i AS CHAR(2)), 'Ten nhan vien ' + CAST(@_i AS CHAR(2)),@_Ma_Bp)

      SET @_i = @_i + 1
END

SET @_i = 1
WHILE @_i <= 20
BEGIN
      SET @_RandomValue = (RAND() * 1000 + RAND() * 1000 + RAND() * 1000)
      SET @_RandomMa = RAND()*10

      IF @_RandomMa = 10 SET @_RandomMa = 0
      SET @_Ma_Nv = 'Ma_Nv' + CAST(@_RandomMa AS CHAR(1))

      INSERT INTO #ChungTu (So_Ct, Dien_Giai, Ma_Nv, Tien)
            VALUES ('So_Ct' + CAST(@_i AS VARCHAR(2)), 'Chung tu so: ' + CAST(@_i AS VARCHAR(2)), @_Ma_Nv, @_RandomValue)

      SET @_i = @_i + 1
END



-- SELECT * FROM #DMBP
-- SELECT * FROM #DMNV
-- SELECT * FROM #ChungTu
/*--------------------------------------------------------------------------*/
-- Viết thủ tục cho 2 kết quả như sau
-- 1. Tổng doanh số bán hàng theo thứ tự giảm dần

-- So_Ct____________Ma_Nv_________Dien_Giai_________Tien
--__________________Ma_NV1____Ten nhan vien 1_______10000
--So_Ct1______________________Chung tu so: 1__________500
--So_Ct3______________________Chung tu so: 3_________2000
--So_Ct7______________________Chung tu so: 7_________7500
--__________________Ma_NV3____Ten nhan vien 1________6000
--So_Ct2______________________Chung tu so: 2_________6000
--.......................................................
--_______________________________Tong cong__________22000
GO
IF OBJECT_ID('tempdb..#Test') IS NOT NULL
DROP TABLE #Test;
SELECT ct.So_Ct, ct.Ma_Nv, MAX(ct.Dien_Giai) AS Dien_Giai, SUM(ct.Tien) AS Tien, 0 AS IsGroup, 1 AS Sort
INTO #Test
FROM #ChungTu ct
GROUP BY ct.So_Ct, ct.Ma_Nv
UNION ALL
SELECT '' AS So_Ct, nv.Ma AS Ma_Nv, MAX(nv.Ten) AS Dien_Giai, ISNULL(SUM(ct.Tien), 0) AS Tien, 0 AS IsGroup, 0 AS Sort
FROM #DMNV nv LEFT JOIN #ChungTu ct ON nv.Ma = ct.Ma_Nv
GROUP BY nv.Ma
UNION ALL
SELECT '' AS So_Ct, '' AS Ma_Nv, N'Tổng cộng' AS Dien_Giai, SUM(ct.Tien) AS Tien, 1 AS IsGroup, 2 AS Sort
FROM #ChungTu ct;

SELECT So_Ct, 
      CASE
          WHEN So_Ct <> '' THEN ''
          ELSE Ma_Nv
      END AS Ma_Nv,
      Dien_Giai, Tien, IsGroup, Sort
FROM #Test
ORDER BY IsGroup, SUM(Tien) OVER(PARTITION BY Ma_Nv) DESC, Sort, Tien;


-- 2. Tổng lợi nhuận của từng nhân viên, bộ phận (Doanh thu trừ chi phí) giảm dần.

-- (Trong đó: Chi phí bộ phận được chia theo tỷ lệ doanh thu của từng bộ phận)
-- (Tổng chi phí từng BP được chia đều cho số lượng người trong bộ phận đó)
-- So_Ct____________Ma_________Dien_Giai___________Tien_DT__________Tien_CP_________Lai_Lo
--__________________Ma_BP1____Ten bo phan 1_________14000_____________8000___________6000
--__________________Ma_NV1____Ten nhan vien 1_______10000_____________4000___________6000
--So_Ct1______________________Chung tu so: 1__________500_______________________________0
--So_Ct3______________________Chung tu so: 3_________2000 ______________________________0
--So_Ct7______________________Chung tu so: 7_________7500_______________________________0
--__________________Ma_NV2____Ten nhan vien 2________4000_____________4000______________0
--So_Ct8______________________Chung tu so: 8_________4000_______________________________0

--__________________Ma_BP4______Ten bo phan 4________7000_____________4000___________3000
--__________________Ma_NV3____Ten nhan vien 1________6000_____________2000___________4000
--So_Ct2______________________Chung tu so: 2_________6000_______________________________0
--__________________Ma_NV7____Ten nhan vien 7________1000_____________2000__________-1000
--So_Ct8______________________Chung tu so: 8_________1000_____________2000__________-1000
--_______________________________Tong cong__________21000____________12000___________9000

GO
-- Chi phí cho các bộ phận (Đồ dùng văn phòng phẩm, điện nước cho BP) được xác định sẵn như sau
DECLARE @_Tien_CP NUMERIC(18, 0)
SET @_Tien_CP = ISNULL((SELECT SUM(Tien) FROM #ChungTu), 0) / (RAND() * 10)
-- SELECT @_Tien_CP AS Tien_Cp

-----------------------------BÀI LÀM-----------------------------

IF OBJECT_ID('tempdb..#CostTable') IS NOT NULL
DROP TABLE #CostTable;
SELECT bp.Ma, MAX(bp.Ten) AS Ten, ISNULL(SUM(ct.Tien),0) AS Tien, ISNULL(SUM(ct.Tien),0) * 100 / ct1.Tien AS PhanTram,
            ISNULL(SUM(ct.Tien),0) * @_Tien_CP / ct1.Tien AS TienCpBP, COUNT(DISTINCT nv.Ma) AS SLNV,
            CASE WHEN COUNT(DISTINCT nv.Ma) <> 0 THEN (ISNULL(SUM(ct.Tien),0) * @_Tien_CP / ct1.Tien) / COUNT(DISTINCT nv.Ma)
                        ELSE 0 END AS TienCpNv
INTO #CostTable
FROM #DMBP bp LEFT JOIN #DMNV nv ON bp.Ma = nv.Ma_Bp
                  LEFT JOIN #ChungTu ct ON nv.Ma = ct.Ma_Nv
                  CROSS JOIN (SELECT SUM(Tien) AS Tien FROM #ChungTu) ct1
GROUP BY bp.Ma, ct1.Tien;
--Sắp xếp theo mã bộ phận
SELECT ct.So_Ct, ct.Ma_Nv AS Ma, MAX(ct.Dien_Giai) AS Dien_Giai, SUM(ct.Tien) AS Tien_DT, 0 AS Tien_CP, 0 AS Lai_Lo, nv.Ma_Bp AS Sort_BP, 2 AS Sort_NV
FROM #ChungTu ct LEFT JOIN #DMNV nv ON ct.Ma_Nv = nv.Ma
GROUP BY ct.So_Ct, ct.Ma_Nv, nv.Ma_Bp
UNION ALL
SELECT '' AS So_Ct, nv.Ma AS Ma, MAX(nv.Ten) AS Dien_Giai, ISNULL(SUM(ct.Tien), 0) AS Tien_DT,  cot.TienCpNv AS Tien_CP, 
            ISNULL(SUM(ct.Tien), 0) - cot.TienCpNv AS Lai_Lo, nv.Ma_Bp AS Sort_BP, 1 AS Sort_NV
FROM #DMNV nv LEFT JOIN #ChungTu ct ON nv.Ma = ct.Ma_Nv
                  LEFT JOIN #CostTable cot ON nv.Ma_Bp = cot.Ma
GROUP BY nv.Ma, cot.TienCpNv, nv.Ma_Bp
UNION ALL
SELECT '' AS So_Ct, bp.Ma AS Ma, MAX(bp.Ten) AS Dien_Giai, ISNULL(SUM(ct.Tien), 0) AS Tien_DT,  cot.TienCpBP AS Tien_CP, 
            ISNULL(SUM(ct.Tien), 0) - cot.TienCpBP AS Lai_Lo, bp.Ma AS Sort_BP, 0 AS Sort_NV
FROM #DMBP bp LEFT JOIN #DMNV nv ON bp.Ma = nv.Ma_Bp
                  LEFT JOIN #ChungTu ct ON nv.Ma = ct.Ma_Nv
                  LEFT JOIN #CostTable cot ON bp.Ma = cot.Ma
GROUP BY bp.Ma, cot.TienCpBP
UNION ALL
SELECT '' AS So_Ct, '' AS Ma, N'Tổng cộng' AS Dien_Giai, SUM(ct.Tien) AS Tien_DT, @_Tien_CP AS Tien_CP, SUM(ct.Tien) - @_Tien_CP AS Lai_Lo, 'ZZZZ' AS Sort_BP, 9 AS Sort_NV
FROM #ChungTu ct
ORDER BY Sort_BP, Ma, Sort_NV, Tien_DT;

--Test sắp xếp giảm dần doanh thu nhân viên và bộ phận
SELECT '' AS So_Ct, nv.Ma AS Ma, MAX(nv.Ten) AS Dien_Giai, ISNULL(SUM(ct.Tien), 0) AS Tien_DT,  cot.TienCpNv AS Tien_CP, 
            ISNULL(SUM(ct.Tien), 0) - cot.TienCpNv AS Lai_Lo, ROW_NUMBER() OVER(ORDER BY ISNULL(SUM(ct.Tien), 0) - cot.TienCpNv DESC) AS SX, nv.Ma_Bp AS SortBP
FROM #DMNV nv LEFT JOIN #ChungTu ct ON nv.Ma = ct.Ma_Nv
                  LEFT JOIN #CostTable cot ON nv.Ma_Bp = cot.Ma
GROUP BY nv.Ma, cot.TienCpNv, nv.Ma_Bp
UNION ALL
SELECT '' AS So_Ct, bp.Ma AS Ma, MAX(bp.Ten) AS Dien_Giai, ISNULL(SUM(ct.Tien), 0) AS Tien_DT,  cot.TienCpNv AS Tien_CP, 
            ISNULL(SUM(ct.Tien), 0) - cot.TienCpNv AS Lai_Lo, ROW_NUMBER() OVER(ORDER BY ISNULL(SUM(ct.Tien), 0) - cot.TienCpNv DESC) AS SX, bp.Ma AS SortBP
FROM #DMBP bp LEFT JOIN #DMNV nv ON bp.Ma = nv.Ma_Bp
                  LEFT JOIN #ChungTu ct ON nv.Ma = ct.Ma_Nv
                  LEFT JOIN #CostTable cot ON bp.Ma = cot.Ma
GROUP BY bp.Ma, cot.TienCpNv
ORDER BY SortBP, SX


--Test 2
GO
-- Bước 1: Tính Lai_Lo từng bộ phận
WITH LaiLoBP AS (
    SELECT 
        bp.Ma AS Ma_BP,
        ISNULL(SUM(ct.Tien), 0) - cot.TienCpBP AS Lai_Lo_BP
    FROM #DMBP bp
    LEFT JOIN #DMNV nv ON bp.Ma = nv.Ma_Bp
    LEFT JOIN #ChungTu ct ON nv.Ma = ct.Ma_Nv
    LEFT JOIN #CostTable cot ON bp.Ma = cot.Ma
    GROUP BY bp.Ma, cot.TienCpBP
)

-- Bước 2: Gộp nhân viên và bộ phận
SELECT 
    '' AS So_Ct,
    nv.Ma AS Ma,
    MAX(nv.Ten) AS Dien_Giai,
    ISNULL(SUM(ct.Tien), 0) AS Tien_DT,
    cot.TienCpNv AS Tien_CP,
    ISNULL(SUM(ct.Tien), 0) - cot.TienCpNv AS Lai_Lo,
    ROW_NUMBER() OVER(PARTITION BY nv.Ma_Bp ORDER BY ISNULL(SUM(ct.Tien), 0) - cot.TienCpNv DESC) AS SX,
    nv.Ma_Bp AS SortBP,
    1 AS Cap--,
    --lb.Lai_Lo_BP
FROM #DMNV nv
LEFT JOIN #ChungTu ct ON nv.Ma = ct.Ma_Nv
LEFT JOIN #CostTable cot ON nv.Ma_Bp = cot.Ma
GROUP BY nv.Ma, cot.TienCpNv, nv.Ma_Bp

UNION ALL

SELECT 
    '' AS So_Ct,
    bp.Ma AS Ma,
    MAX(bp.Ten) AS Dien_Giai,
    ISNULL(SUM(ct.Tien), 0) AS Tien_DT,
    cot.TienCpBP AS Tien_CP,
    ISNULL(SUM(ct.Tien), 0) - cot.TienCpBP AS Lai_Lo,
    ROW_NUMBER() OVER(ORDER BY ISNULL(SUM(ct.Tien), 0) - cot.TienCpBP DESC) AS SX,
    bp.Ma AS SortBP,
    0 AS Cap
FROM #DMBP bp
LEFT JOIN #DMNV nv ON bp.Ma = nv.Ma_Bp
LEFT JOIN #ChungTu ct ON nv.Ma = ct.Ma_Nv
LEFT JOIN #CostTable cot ON bp.Ma = cot.Ma
GROUP BY bp.Ma, cot.TienCpBP
-- Bước 3: Sắp xếp toàn bộ
ORDER BY SX, SortBP, Cap ASC, Lai_Lo DESC
