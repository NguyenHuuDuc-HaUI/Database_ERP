IF OBJECT_ID('TempDb..#_OpenInventory') IS NOT NULL DROP TABLE #_OpenInventory
SELECT TOP 0 CAST('' AS VARCHAR(3)) AS BranchCode, CAST(0 AS INT) AS FiscalYear, 
		CAST('' AS VARCHAR(24)) AS ItemCode, CAST(0 AS NUMERIC(15, 4)) AS Quantity, 	CAST(0 AS NUMERIC(18, 2)) AS UnitPrice, CAST(0 AS NUMERIC(18, 2)) AS Amount
INTO #_OpenInventory


IF OBJECT_ID('TempDb..#_ItemReceipt') IS NOT NULL DROP TABLE #_ItemReceipt
SELECT TOP 0 CAST('' AS VARCHAR(3)) AS BranchCode, CAST(NULL AS DATE) AS DocDate, CAST('' AS NVARCHAR(32)) AS DocNo, 
		CAST('' AS VARCHAR(24)) AS ItemCode, CAST(0 AS NUMERIC(15, 4)) AS Quantity, CAST(0 AS NUMERIC(18, 2)) AS UnitPrice, CAST(0 AS NUMERIC(18, 2)) AS Amount
INTO #_ItemReceipt

IF OBJECT_ID('TempDb..#_ItemIssue') IS NOT NULL DROP TABLE #_ItemIssue
SELECT TOP 0 CAST('' AS VARCHAR(3)) AS BranchCode, CAST(NULL AS DATE) AS DocDate, CAST('' AS NVARCHAR(32)) AS DocNo, 
		CAST('' AS VARCHAR(24)) AS ItemCode, CAST(0 AS NUMERIC(15, 4)) AS Quantity, CAST(0 AS NUMERIC(18, 2)) AS UnitPrice, CAST(0 AS NUMERIC(18, 2)) AS Amount
INTO #_ItemIssue

-- Chèn dữ liệu
INSERT INTO #_OpenInventory (BranchCode, FiscalYear, ItemCode, Quantity, Amount)
SELECT 'A01', '2019', 'VT01', 10, 500000 UNION ALL
SELECT 'A01', '2019', 'VT02', 15, 30000 UNION ALL
SELECT 'A01', '2019', 'VT03', 20, 100000 UNION ALL
SELECT 'A01', '2019', 'VT04', 3, 10

INSERT INTO #_ItemReceipt (BranchCode, DocDate, DocNo, ItemCode, Quantity, Amount)
SELECT 'A01', '20200101', 'NK01', 'VT01', 5, 260000 UNION ALL
SELECT 'A01', '20190101', 'NK01', 'VT01', 5, 260000 UNION ALL
SELECT 'A01', '20190105', 'NK02', 'VT02', 4, 60000 UNION ALL
SELECT 'A01', '20190110', 'NK03', 'VT01', 8, 360000 UNION ALL
SELECT 'A01', '20190115', 'NK04', 'VT03', 5, 40000 UNION ALL
SELECT 'A01', '20190201', 'NK06', 'VT01', 4, 230000 UNION ALL
SELECT 'A01', '20190206', 'NK07', 'VT02', 6, 90000 UNION ALL
SELECT 'A01', '20210201', 'NK08', 'VT03', 5, 40000


INSERT INTO #_ItemIssue (BranchCode, DocDate, DocNo, ItemCode, Quantity, Amount)
SELECT 'A01', '20220130', 'XK01', 'VT01', 7, NULL  UNION ALL
SELECT 'A01', '20220127', 'XK01', 'VT01', 3, NULL  UNION ALL
SELECT 'A01', '20190130', 'XK01', 'VT01', 7, NULL  UNION ALL
SELECT 'A01', '20190105', 'XK01', 'VT01', 2, NULL  UNION ALL
SELECT 'A01', '20200130', 'XK02', 'VT02', 8, NULL UNION ALL
SELECT 'A01', '20190130', 'XK02', 'VT02', 8, NULL UNION ALL
SELECT 'A01', '20230130', 'XK03', 'VT03', 1, NULL UNION ALL
SELECT 'A01', '20190215', 'XK04', 'VT01', 6, NULL  UNION ALL
SELECT 'A01', '20190209', 'XK05', 'VT02', 5, NULL --UNION ALL
--SELECT 'A01', '20190222', 'XK06', 'VT03', 2, NULL UNION ALL
--SELECT 'A01', '20190222', 'XK07', 'VT04', 2, NULL UNION ALL
--SELECT 'A01', '20190222', 'XK07', 'VT04', 1, NULL


UPDATE #_ItemIssue SET UnitPrice = Amount/Quantity
UPDATE #_OpenInventory SET UnitPrice = Amount/Quantity
UPDATE #_ItemReceipt SET UnitPrice = Amount/Quantity


SELECT * FROM #_ItemIssue
SELECT * FROM #_ItemReceipt
SELECT * FROM #_OpenInventory

-- Đề bài: Hoàn thiện 2 trường UnitPrice, Amount ở bang #_ItemIssue. 
-- Tính giá vốn theo 2 cách sau: Trung bình tháng và trung bình di động
-- Yêu cầu: Viết ra phương pháp rồi mới viết code

--TRUNG BÌNH THÁNG
--Giá xuất hàng tồn kho = (Giá trị tồn kho đầu kỳ + Giá trị nhập kho trong kỳ) / (Số lượng tồn kho đầu kỳ + Số lượng nhập kho trong kỳ)
--DI ĐỘNG
--Đơn giá xuất kho bình quân di động = Giá trị hàng tồn kho trước thời điểm xuất kho / Số lượng hàng hóa tồn kho trước thời điểm xuất kho


SELECT * FROM #_ItemReceipt ORDER BY DocDate
SELECT * FROM #_OpenInventory
DECLARE @_StartDate DATE, @_EndDate DATE

SET @_StartDate = '20190110'
SET @_EndDate = '20200130'

--Tính tồn đầu trước ngày StartDate
IF OBJECT_ID ('Tempdb..#Test1') IS NOT NULL DROP TABLE #Test1
SELECT itre.BranchCode, itre.ItemCode, ISNULL(SUM(itre.Quantity), 0) AS Quantity, ISNULL(SUM(itre.Amount), 0) AS Amount
INTO #Test1
FROM #_ItemReceipt itre
WHERE itre.DocDate < @_StartDate
GROUP BY itre.BranchCode, itre.ItemCode

--Tính tổng tồn đầu
IF OBJECT_ID ('Tempdb..#TongDK') IS NOT NULL DROP TABLE #TongDK
SELECT opin.BranchCode, opin.ItemCode, ISNULL(t1.Quantity, 0) + ISNULL(opin.Quantity, 0) AS Quantity, ISNULL(t1.Amount, 0) + ISNULL(opin.Amount , 0) AS Amount
INTO #TongDK
FROM #_OpenInventory opin FULL OUTER JOIN #Test1 t1 ON opin.BranchCode = t1.BranchCode AND opin.ItemCode = t1.ItemCode

SELECT * FROM #TongDK

--Tính tổng trong kỳ
IF OBJECT_ID ('Tempdb..#Test2') IS NOT NULL DROP TABLE #Test2
SELECT itre.BranchCode, itre.ItemCode, ISNULL(SUM(itre.Quantity), 0) AS Quantity, ISNULL(SUM(itre.Amount), 0) AS Amount
INTO #Test2
FROM #_ItemReceipt itre
WHERE itre.DocDate BETWEEN @_StartDate AND @_EndDate
GROUP BY itre.BranchCode, itre.ItemCode
SELECT * FROM #Test2

--Tính giá TB THÁNG
IF OBJECT_ID ('Tempdb..#TinhGia') IS NOT NULL DROP TABLE #TinhGia
SELECT ISNULL(tdk.BranchCode, t2.BranchCode) AS BranchCode, ISNULL(tdk.ItemCode, t2.ItemCode) AS ItemCode, 
		ISNULL(tdk.Quantity, 0) + ISNULL(t2.Quantity, 0) AS TongSL,
		ISNULL(tdk.Amount, 0) + ISNULL(t2.Amount, 0) AS TongGT,
		CASE WHEN ISNULL(tdk.Quantity, 0) + ISNULL(t2.Quantity, 0) <> 0
					THEN (ISNULL(tdk.Amount, 0) + ISNULL(t2.Amount, 0))/(ISNULL(tdk.Quantity, 0) + ISNULL(t2.Quantity, 0))
					ELSE 0
				END AS GiaTB
INTO #TinhGia
FROM #TongDK tdk FULL OUTER JOIN #Test2 t2 ON tdk.BranchCode = t2.BranchCode AND tdk.ItemCode = t2.ItemCode

--UPDATE đơn giá
UPDATE #_ItemIssue
SET UnitPrice = ISNULL(tg.GiaTB, 0)
FROM #TinhGia tg, #_ItemIssue itis
WHERE tg.BranchCode = itis.BranchCode AND tg.ItemCode = itis.ItemCode

--UPDATE giá
UPDATE #_ItemIssue
SET Amount = Quantity * UnitPrice

SELECT * FROM #_ItemIssue
SELECT * FROM #TinhGia