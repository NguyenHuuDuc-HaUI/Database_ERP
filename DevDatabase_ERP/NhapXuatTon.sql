
SET NOCOUNT ON;
SET DATEFORMAT DMY;

-- Danh mục vật tư
IF OBJECT_ID('TempDb..#DmVt') IS NOT NULL DROP TABLE #DmVt;
CREATE TABLE #DmVt 
(	Ma_Vt VARCHAR(16), 
	Ten_Vt VARCHAR(88)
);
INSERT INTO #DmVt (Ma_Vt, Ten_Vt) VALUES ('VT01', 'Vat tu 01')
INSERT INTO #DmVt (Ma_Vt, Ten_Vt) VALUES ('VT02', 'Vat tu 02')
INSERT INTO #DmVt (Ma_Vt, Ten_Vt) VALUES ('VT03', 'Vat tu 03')
INSERT INTO #DmVt (Ma_Vt, Ten_Vt) VALUES ('VT04', 'Vat tu 04')
INSERT INTO #DmVt (Ma_Vt, Ten_Vt) VALUES ('VT05', 'Vat tu 05')

-- Tồn đầu
IF OBJECT_ID('TempDb..#Ton_Dau') IS NOT NULL DROP TABLE #Ton_Dau;
CREATE TABLE #Ton_Dau 
(	Ma_Kho VARCHAR(16), 
	Ma_Vt VARCHAR(16), 
	Ton_Dau NUMERIC(18, 0)
);

INSERT INTO #Ton_Dau (Ma_Kho, Ma_Vt, Ton_Dau) VALUES ('K1', 'VT01', 15)
INSERT INTO #Ton_Dau (Ma_Kho, Ma_Vt, Ton_Dau) VALUES ('K1', 'VT02', 20)
INSERT INTO #Ton_Dau (Ma_Kho, Ma_Vt, Ton_Dau) VALUES ('K1', 'VT05', 8)

-- Nhập xuất trong kỳ
IF OBJECT_ID('TempDb..#Nhap_Xuat') IS NOT NULL DROP TABLE #Nhap_Xuat;
CREATE TABLE #Nhap_Xuat 
(	Ngay_Ct Smalldatetime,
	Ma_Kho VARCHAR(16), 
	Ma_Vt VARCHAR(16), 
	Nhap NUMERIC(18, 0),
	Xuat NUMERIC(18, 0)
);

INSERT INTO #Nhap_Xuat (Ngay_Ct, Ma_Kho, Ma_Vt, Nhap, Xuat) VALUES ('01/01/25', 'K1', 'VT01', 4, 0)
INSERT INTO #Nhap_Xuat (Ngay_Ct, Ma_Kho, Ma_Vt, Nhap, Xuat) VALUES ('02/01/25', 'K1', 'VT01', 0, 8)
INSERT INTO #Nhap_Xuat (Ngay_Ct, Ma_Kho, Ma_Vt, Nhap, Xuat) VALUES ('03/01/25', 'K1', 'VT01', 5, 0)
INSERT INTO #Nhap_Xuat (Ngay_Ct, Ma_Kho, Ma_Vt, Nhap, Xuat) VALUES ('04/01/25', 'K1', 'VT01', 0, 7)
INSERT INTO #Nhap_Xuat (Ngay_Ct, Ma_Kho, Ma_Vt, Nhap, Xuat) VALUES ('05/01/25', 'K1', 'VT01', 1, 0)
INSERT INTO #Nhap_Xuat (Ngay_Ct, Ma_Kho, Ma_Vt, Nhap, Xuat) VALUES ('05/01/25', 'K1', 'VT01', 6, 0)
INSERT INTO #Nhap_Xuat (Ngay_Ct, Ma_Kho, Ma_Vt, Nhap, Xuat) VALUES ('01/01/25', 'K1', 'VT03', 10, 0)
INSERT INTO #Nhap_Xuat (Ngay_Ct, Ma_Kho, Ma_Vt, Nhap, Xuat) VALUES ('01/02/25', 'K1', 'VT05', 0, 5)
INSERT INTO #Nhap_Xuat (Ngay_Ct, Ma_Kho, Ma_Vt, Nhap, Xuat) VALUES ('01/04/25', 'K1', 'VT02', 0, 12)
INSERT INTO #Nhap_Xuat (Ngay_Ct, Ma_Kho, Ma_Vt, Nhap, Xuat) VALUES ('01/05/25', 'K2', 'VT04', 14, 0)
INSERT INTO #Nhap_Xuat (Ngay_Ct, Ma_Kho, Ma_Vt, Nhap, Xuat) VALUES ('01/05/25', 'K2', 'VT04', 0, 10)

SELECT * FROM #Ton_Dau
SELECT * FROM #Nhap_Xuat

/* Yêu cầu:
1/ Viết ra báo cáo dạng Nhập - Xuất - Tồn cơ bản:
	- Điều kiện lọc là 
	  + Từ ngày - đến ngày: Tồn đầu = số tồn đầu tại "Từ ngày"
							Nhập, Xuất = số phát sinh trong khoảng thời gian
							Tồn cuối = số tồn cuối tại "Đến ngày"
	  + Ma_Kho: Truyền vào kho nào thì lên kho đó, không truyền kho thì lên hết.
	- Thêm dòng Tổng cộng tất cả

	|Ma_Kho           Ma_Vt				Ton_Dau        Nhap           Xuat           Ton_Cuoi
	|---------------- ----------------	-------------- -------------- -------------- ------------
	|K1               VT01 - Vat tu 01  15              4               0              19
	|K1               VT02 - Vat tu 02  20              0              12               8
	|K1               VT03 - Vat tu 03   0             10               0              10
	|K1               VT05 - Vat tu 04   8              0               5               3
	|K2               VT04 - Vat tu 05   0             14              10               4
	| 				  Tong cong			43             28              27              44
	|---------------- ---------------- -------------- -------------- -------------- ------------
*/
DECLARE @_StartDate DATE, @_EndDate DATE, @_Ma_Kho VARCHAR(16)

SET @_StartDate = '03/02/25'
SET @_EndDate = '01/04/25'
SET @_Ma_Kho = ''

IF OBJECT_ID('tempdb..#Test1') IS NOT NULL
DROP TABLE #Test1;
SELECT ISNULL(nx.Ma_Kho, td.Ma_Kho) AS Ma_Kho, vt.Ma_Vt + ' - ' + vt.Ten_Vt AS Ma_Vt, ISNULL(td.Ton_Dau, 0) 
		+ ISNULL(SUM(CASE WHEN nx.Ngay_Ct < @_StartDate THEN nx.Nhap ELSE 0 END), 0)
		- ISNULL(SUM(CASE WHEN nx.Ngay_Ct < @_StartDate THEN nx.Xuat ELSE 0 END), 0) AS Ton_Dau,
		0 AS Nhap, 0 AS Xuat
INTO #Test1
FROM #Nhap_Xuat nx LEFT JOIN #Ton_Dau td ON nx.Ma_Vt = td.Ma_Vt
					LEFT JOIN #DmVt vt ON nx.Ma_Vt = vt.Ma_Vt AND (nx.Ma_Kho = @_Ma_Kho OR @_Ma_Kho IS NULL OR @_Ma_Kho = '')
GROUP BY ISNULL(nx.Ma_Kho, td.Ma_Kho), vt.Ma_Vt, vt.Ten_Vt, td.Ton_Dau;

INSERT INTO #Test1 (Ma_Kho, Ma_Vt, Ton_Dau, Nhap, Xuat)
SELECT nx.Ma_Kho AS Ma_Kho, vt.Ma_Vt + ' - ' + vt.Ten_Vt AS Ma_Vt, 
	0 AS Ton_Dau, 
	ISNULL(SUM(nx.Nhap), 0) AS Nhap,
	ISNULL(SUM(nx.Xuat), 0) AS Xuat
FROM #Nhap_Xuat nx LEFT JOIN #DmVt vt ON nx.Ma_Vt = vt.Ma_Vt
WHERE nx.Ngay_Ct BETWEEN @_StartDate AND @_EndDate AND (nx.Ma_Kho = @_Ma_Kho OR @_Ma_Kho IS NULL OR @_Ma_Kho = '')
GROUP BY nx.Ma_Kho, vt.Ma_Vt, vt.Ten_Vt;

SELECT t1.Ma_Kho, t1.Ma_Vt, SUM(t1.Ton_Dau) AS Ton_Dau, SUM(t1.Nhap) AS Nhap, SUM(t1.Xuat) AS Xuat, SUM(t1.Ton_Dau) + SUM(t1.Nhap) - SUM(t1.Xuat) AS Ton_Cuoi, 0 AS IsGroup
FROM #Test1 t1
WHERE t1.Ma_Kho = @_Ma_Kho OR @_Ma_Kho IS NULL OR @_Ma_Kho = ''
GROUP BY t1.Ma_Kho, t1.Ma_Vt
UNION ALL
SELECT '' AS Ma_Kho, N'Tổng cộng' AS Ma_Vt, SUM(t1.Ton_Dau) AS Ton_Dau, SUM(t1.Nhap) AS Nhap, SUM(t1.Xuat) AS Xuat, SUM(t1.Ton_Dau) + SUM(t1.Nhap) - SUM(t1.Xuat) AS Ton_Cuoi, 1 AS IsGroup
FROM #Test1 t1
WHERE t1.Ma_Kho = @_Ma_Kho OR @_Ma_Kho IS NULL OR @_Ma_Kho = ''
ORDER BY IsGroup, Ma_Kho;

/*
2/ Viết ra báo cáo dạng Nhập - Xuất - Tồn theo từng lần nhập, xuất (nhóm theo ngày, loại nhập - xuất):
	- Điều kiện lọc là Từ ngày đến ngày, Ma_Vt, Ma_Kho. 
	- Không yêu cầu phải tính tổng cộng
	- Mỗi vật tư có một dòng tồn đầu. Cột Tồn là tồn cuối sau mỗi lần nhập - xuất

	|Ngay_Ct	Ma_Vt           Nhap            Xuat			Ton  
	|------ ---------------- ---------------- -------------- -------------- 
	|			Kho K1		 				
	|			 Ton dau VT01     0               0				15
	|01/01		  VT01            4               0	            19  
	|    		 Ton dau VT02     0               0				20
	|04/01		  VT02            0              12	             8 
	|    		 Ton dau VT03     0               0				 0
	|01/01		  VT03            0              10	            10
	|    		 Ton dau VT05     0               0				 8
	|02/01		  VT05            0               5	             3
	|			Kho K2		
	|			 Ton dau VT04     0               0				 0
	|05/01		  VT04           14               0	            14
	|05/01		  VT04            0              10	             4
	|------ ---------------- ---------------- -------------- -------------
---------------------------------------------------------------------
*/
GO
DECLARE @_StartDate DATE, @_EndDate DATE, @_Ma_Kho VARCHAR(16)

SET @_StartDate = '01/01/25'
SET @_EndDate = '01/06/25'
SET @_Ma_Kho = ''

IF OBJECT_ID('tempdb..#TempTable') IS NOT NULL
DROP TABLE #TempTable;
SELECT NULL AS Ngay_Ct, 'Kho ' + nx.Ma_Kho AS Ma_Vt, 0 AS Nhap, 0 AS Xuat, 0 AS Ton, nx.Ma_Kho AS Sort_Kho, 1 AS IsGroup, '' AS Sort_VT
INTO #TempTable
FROM #Nhap_Xuat nx
GROUP BY nx.Ma_Kho
UNION ALL
SELECT NULL AS Ngay_Ct, 'Ton dau ' + vt.Ma_Vt AS Ma_Vt, 0 AS Nhap, 0 AS Xuat, ISNULL(td.Ton_Dau, 0)
		+ ISNULL(SUM(CASE WHEN nx.Ngay_Ct < @_StartDate THEN nx.Nhap ELSE 0 END), 0)
		- ISNULL(SUM(CASE WHEN nx.Ngay_Ct < @_StartDate THEN nx.Xuat END), 0) AS Ton, 
		COALESCE(nx.Ma_Kho, td.Ma_Kho) AS Sort_Kho, 2 AS IsGroup, vt.Ma_Vt AS Sort_VT
FROM #DmVt vt  	LEFT JOIN #Nhap_Xuat nx ON vt.Ma_Vt = nx.Ma_Vt
				LEFT JOIN #Ton_Dau td ON vt.Ma_Vt = td.Ma_Vt AND vt.Ma_Vt = nx.Ma_Vt
GROUP BY vt.Ma_Vt, ISNULL(td.Ton_Dau, 0), COALESCE(nx.Ma_Kho, td.Ma_Kho)
UNION ALL
SELECT nx.Ngay_Ct, nx.Ma_Vt, ISNULL(SUM(nx.Nhap), 0) AS Nhap, ISNULL(SUM(nx.Xuat), 0) AS Xuat, ISNULL(SUM(nx.Nhap), 0) - ISNULL(SUM(nx.Xuat), 0) AS Ton, 
		nx.Ma_Kho AS Sort_Kho, 3 AS IsGroup, nx.Ma_Vt AS Sort_VT
FROM #Nhap_Xuat nx
WHERE nx.Ngay_Ct BETWEEN @_StartDate AND @_EndDate
GROUP BY nx.Ngay_Ct, nx.Ma_Vt, nx.Ma_Kho;

SELECT tt.Ngay_Ct, tt.Ma_Vt, tt.Nhap, tt.Xuat, SUM(tt.Ton) OVER(PARTITION BY tt.Sort_VT, tt.Sort_Kho ORDER BY Ngay_Ct) AS Ton
FROM #TempTable tt
ORDER BY Sort_Kho, Sort_VT, IsGroup;
