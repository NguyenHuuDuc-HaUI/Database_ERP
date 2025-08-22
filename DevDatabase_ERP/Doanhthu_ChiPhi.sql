-- Cho dữ liệu có sẵn như sau:
SET NOCOUNT ON;
IF OBJECT_ID('TempDb..#CtTmp') IS NOT NULL DROP TABLE #CtTmp;
CREATE TABLE #CtTmp 
	(
		Ngay_Ct		Smalldatetime	NOT NULL DEFAULT '',
		So_Ct		NVARCHAR(20)	NOT NULL DEFAULT '',
		Dien_Giai	NVARCHAR(254)	NOT NULL DEFAULT '',
		Tk_No		NVARCHAR(20)	NOT NULL DEFAULT '',
		Tk_Co		NVARCHAR(20)	NOT NULL DEFAULT '',
		Tien		NUMERIC(18, 0)	NOT NULL DEFAULT 0,
		Ma_Bp		NVARCHAR(16)	NOT NULL DEFAULT '',
	)

INSERT INTO #CtTmp (Ngay_Ct, So_Ct, Dien_Giai, Tk_No, Tk_Co, Tien, Ma_Bp)
SELECT '20120802', '0001', N'Chứng từ số 1', '1311', '5111', 12000, 'BP01' UNION ALL 
SELECT '20120802', '0001', N'Chứng từ số 1', '1311', '33311', 1200, 'BP03' UNION ALL 
SELECT '20120813', '0002', N'Chứng từ số 2', '1311', '5121', 15000, 'BP01' UNION ALL 
SELECT '20120813', '0003', N'Chứng từ số 3', '6411', '1111', 11000, 'BP01' UNION ALL 
SELECT '20120814', '0004', N'Chứng từ số 4', '6421', '1121', 10000, 'BP01' UNION ALL 
SELECT '20120822', '0005', N'Chứng từ số 5', '6418', '1112', 18000, 'BP01' UNION ALL 
SELECT '20120822', '0006', N'Chứng từ số 6', '1311', '5212',  5000, 'BP05' UNION ALL 
SELECT '20120825', '0007', N'Chứng từ số 7', '1111', '5121', 12000, 'BP02' UNION ALL 
SELECT '20120831', '0008', N'Chứng từ số 8', '6211', '1521', 17000, 'BP02' UNION ALL 
SELECT '20120831', '0009', N'Chứng từ số 9', '6211', '1521', 17000, 'BP02' UNION ALL 
SELECT '20120831', '0010', N'Chứng từ số 10','1311', '5211',  9000, 'BP02' UNION ALL 
SELECT '20120831', '0011', N'Chứng từ số 11','6111', '1311',  9119, 'BP09'


IF OBJECT_ID('TempDb..#DmBp') IS NOT NULL DROP TABLE #DmBp;
CREATE TABLE #DmBp 
	(
		Ma_Bp NVARCHAR(16) NOT NULL DEFAULT '',
		Ten_Bp NVARCHAR(128) NOT NULL DEFAULT ''
	)

INSERT INTO #DmBp (Ma_Bp, Ten_Bp)
SELECT N'BP01', N'Bộ phận 1' UNION ALL 
SELECT N'BP02', N'Bộ phận 2' UNION ALL 
SELECT N'BP03', N'Bộ phận 3' UNION ALL 
SELECT N'BP04', N'Bộ phận 4' UNION ALL 
SELECT N'BP05', N'Bộ phận 5'

--SELECT * FROM #CtTmp
--SELECT * FROM #DmBp

/*-------------------------------------
Yêu cầu: Viết query có các điều kiện truyền vào :
	+ Từ ngày...Đến ngày...
	+ Tk_DoanhThu dạng danh sách: Ví dụ [5111,5112]
	+ Tk_ChiPhi dạng danh sách: Ví dụ [641,642,622]
- Doanh thu luôn lấy phát sinh Có của các Tk trong list Tk_DoanhThu (Bỏ qua trường hợp giảm trừ)
- Chi phí luôn lấy phát sinh Nợ của các Tk trong list Tk_ChiPhi (Bỏ qua trường hợp giảm trừ)
- Lợi nhuận = Tổng doanh thu - Tổng chi phí
- Doanh thu, Chi phí chi tiết theo từng tài khoản

1/	Lên được báo cáo liệt kê chi tiết Doanh thu, Chi phí, Lợi nhuận của từng bộ phận, dạng như sau: (8 điểm)
	----------------|------------
	|   Nội dung	|  Giá trị	|
	----------------|------------
	Bộ phận 1		|	
	  Doanh thu		|	27000
		+ 511		|	12000
		+ 512		|	15000
	  Chi phí		|	39000
		+ 641		|	29000
		+ 642		|	10000
	  Lợi nhuận		|	-12000
	Bộ phận 2		|	
	  Doanh thu		|	21000
		+ 512		|	12000
		+ 521		|	9000
	  Chi phí		|	8000
		+ 642		|	8000
	  Lợi nhuận		|	13000
	Bộ phận 5		|	
	  Doanh thu		|	5000
		+ 521		|	5000
	  Chi phí		|	0
	  Lợi nhuận		|	5000
	----------------------------
*/
--Tạo biến truy vấn
DECLARE @_StartDate SMALLDATETIME, @_EndDate SMALLDATETIME, @_Tk_DoanhThu NVARCHAR(MAX), @_Tk_ChiPhi NVARCHAR(MAX)
SET @_StartDate = '20120802'
SET @_EndDate = '20120831'
SET @_Tk_DoanhThu = '' --'5111,33311,5121,1111,1121,11125212,5121,1521,5211,1311'
SET @_Tk_ChiPhi = '' --'1311'

IF OBJECT_ID ('Tempdb..#Test1') IS NOT NULL DROP TABLE #Test1
--Tên bộ phận
SELECT DISTINCT bp.Ten_Bp AS Noi_dung, 0 AS Gia_tri, bp.Ma_Bp AS Sort_MBP, 1 AS ID_Sort
INTO #Test1
FROM #DmBp bp

UNION ALL

--Doanh thu
SELECT N'Doanh thu' AS Noi_dung, COALESCE(SUM(ct.Tien), 0) AS Gia_tri, bp.Ma_Bp AS Sort_MBP, 2 AS ID_Sort
FROM #DmBp bp LEFT JOIN  #CtTmp ct ON ct.Ma_Bp = bp.Ma_Bp 
				AND bp.Ma_Bp IS NOT NULL
				AND (Tk_Co IN	(SELECT VALUE
								FROM STRING_SPLIT(@_Tk_DoanhThu, ',')) OR @_Tk_DoanhThu IS NULL OR @_Tk_DoanhThu = '') 
				AND (ct.Ngay_Ct BETWEEN @_StartDate AND @_EndDate)	
GROUP BY bp.Ma_Bp

UNION ALL

--Chứng từ doanh thu
SELECT '+' + ct.Tk_Co AS Noi_dung, SUM(ct.Tien) AS Gia_tri, ct.Ma_Bp AS Sort_MBP, 3 AS ID_Sort
FROM #CtTmp ct INNER JOIN #DmBp bp ON ct.Ma_Bp = bp.Ma_Bp
WHERE ct.Ma_Bp IS NOT NULL	AND (Tk_Co IN	(SELECT VALUE
											FROM STRING_SPLIT(@_Tk_DoanhThu, ',')) OR @_Tk_DoanhThu IS NULL OR @_Tk_DoanhThu = '') 
							AND (ct.Ngay_Ct BETWEEN @_StartDate AND @_EndDate)
GROUP BY ct.Tk_Co, ct.Ma_Bp
UNION ALL

--Chi phí
SELECT N'Chi phí' AS Noi_dung, COALESCE(SUM(ct.Tien), 0) AS Gia_tri, bp.Ma_Bp AS Sort_MBP, 4 AS ID_Sort
FROM #DmBp bp	LEFT JOIN  #CtTmp ct ON ct.Ma_Bp = bp.Ma_Bp 
				AND bp.Ma_Bp IS NOT NULL
				AND (Tk_No IN	(SELECT VALUE
								FROM STRING_SPLIT(@_Tk_ChiPhi, ',')) OR @_Tk_DoanhThu IS NULL OR @_Tk_DoanhThu = '') 
				AND (ct.Ngay_Ct BETWEEN @_StartDate AND @_EndDate)
GROUP BY bp.Ma_Bp


UNION ALL

--Chứng từ chi phí
SELECT '+' + ct.Tk_No AS Noi_dung, SUM(ct.Tien) AS Gia_tri, ct.Ma_Bp AS Sort_MBP, 5 AS ID_Sort
FROM #CtTmp ct INNER JOIN #DmBp bp ON ct.Ma_Bp = bp.Ma_Bp
WHERE ct.Ma_Bp IS NOT NULL  AND (Tk_No IN	(SELECT VALUE
											FROM STRING_SPLIT(@_Tk_ChiPhi, ',')) OR @_Tk_DoanhThu IS NULL OR @_Tk_DoanhThu = '') 
							AND (ct.Ngay_Ct BETWEEN @_StartDate AND @_EndDate)
GROUP BY ct.Tk_No, ct.Ma_Bp
ORDER BY Sort_MBP, ID_Sort

--Cập nhật dữ liệu lợi nhuận
INSERT INTO #Test1 (Noi_dung, Gia_tri, Sort_MBP, ID_Sort)
SELECT	N'Lợi nhuận', 
		ISNULL(SUM(CASE WHEN t1.ID_Sort = 2 THEN t1.Gia_tri ELSE 0 END - CASE WHEN t1.ID_Sort = 4 THEN t1.Gia_tri ELSE 0 END), 0), 
		t1.Sort_MBP, 
		6
FROM #Test1 t1
WHERE t1.Sort_MBP IS NOT NULL 
GROUP BY t1.Sort_MBP

SELECT Noi_dung, Gia_tri
FROM #Test1
ORDER BY Sort_MBP, ID_Sort

-----------------------------------------------------------------------------------


/*
2/	Dựa trên kết quả bài 1, lên được báo cáo dạng cột cho từng bộ phận như sau: (2 điểm)
	----------------|------------------------------------
	|   Nội dung	|	BP01	|	BP02	|	BP05	|
	----------------|------------------------------------
	Doanh thu		|	27000	|	21000	|	5000
		+ 511		|	12000	|	0		|	0
		+ 512		|	15000	|	12000	|	0
		+ 521		|	0		|	9000	|	5000
	Chi phí			|	39000	|	8000	|	0
		+ 641		|	29000	|	0		|	0
		+ 642		|	10000	|	8000	|	0
	Lợi nhuận		|	-12000	|	13000	|	5000

-- Lưu tên file: Tên_PTSP_Bai5
--------------------------------------------*/

--RETURN
--SELECT *
--FROM #CtTmp JOIN #DmBp ON #DmBp.Ma_Bp = #CtTmp.Ma_Bp 
------------------------Bài làm-------------------------

/**/

--SELECT Noi_dung, Gia_tri
--FROM #Test1
--ORDER BY Sort_MBP, ID_Sort

DECLARE @_Column NVARCHAR(MAX), @_Str NVARCHAR(MAX);

-- Tạo danh sách bộ phận động (danh sách cột pivot)
SELECT @_Column = STRING_AGG(QUOTENAME(Ma_Bp), ',')
FROM (SELECT DISTINCT Ma_Bp FROM #DmBp WHERE Ma_Bp IS NOT NULL) AS BpList;

SET @_Str = '
SELECT Noi_dung, ' + @_Column + '
FROM (
    SELECT 
        CASE 
            WHEN ID_Sort = 2 THEN N'''+N'Doanh thu'+'''
            WHEN ID_Sort = 3 THEN N'''' + Noi_dung -- Chứng từ doanh thu
            WHEN ID_Sort = 4 THEN N'''+N'Chi phí'+'''
            WHEN ID_Sort = 5 THEN N'''' + Noi_dung -- Chứng từ chi phí 
            WHEN ID_Sort = 6 THEN N'''+N'Lợi nhuận'+'''
        END AS Noi_dung,
        Gia_tri, 
        Sort_MBP,
        ID_Sort
    FROM #Test1
) AS SourceTable
PIVOT (
    SUM(Gia_tri) FOR Sort_MBP IN (' + @_Column + ')
) AS PivotTable
WHERE Noi_dung IS NOT NULL
ORDER BY 
    CASE 
        WHEN Noi_dung = N'''+N'Doanh thu'+''' THEN 1
        WHEN Noi_dung LIKE N''+%'' AND ID_Sort = 3 THEN 2  -- Chứng từ doanh thu
        WHEN Noi_dung = N'''+N'Chi phí'+''' THEN 3
        WHEN Noi_dung LIKE N''+%'' AND ID_Sort = 5 THEN 4  -- Chứng từ chi phí
        WHEN Noi_dung = N'''+N'Lợi nhuận'+''' THEN 5
        ELSE 6
    END, 
    ID_Sort;
';

-- Thực thi câu lệnh động
EXEC sp_executesql @_Str;


