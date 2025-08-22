GO
--------------------BÀI 1--------------------
--Cho sẵn dữ liệu như sau:
SET NOCOUNT ON;
IF OBJECT_ID('TempDb..#DMBP') IS NOT NULL DROP TABLE #DMBP;
CREATE TABLE #DMBP (Code VARCHAR(16), Name VARCHAR(32));

IF OBJECT_ID('TempDb..#DMDT') IS NOT NULL DROP TABLE #DMDT
CREATE TABLE #DMDT (Code VARCHAR(16), Name VARCHAR(32));

IF OBJECT_ID('TempDb..#DMKM') IS NOT NULL DROP TABLE #DMKM
CREATE TABLE #DMKM (Code VARCHAR(16), Name VARCHAR(32));

IF OBJECT_ID('TempDb..#ChungTu') IS NOT NULL DROP TABLE #ChungTu
CREATE TABLE #ChungTu (So_Ct VARCHAR(10), Ngay DATE, Dien_Giai VARCHAR(32), Ma_Bp VARCHAR(16), Ma_Dt VARCHAR(16), Ma_Km VARCHAR(16), Tien NUMERIC(18,0));

DECLARE @_i NUMERIC(18,0), @_RandomCode INT, @_RandomValue NUMERIC(18,0),
		@_Ma_Bp VARCHAR(16), @_Ma_Dt VARCHAR(16), @_Ma_Km VARCHAR(16)

SET @_i = 0
WHILE @_i <=9
BEGIN

	INSERT INTO #DMBP(Code, Name)
		VALUES('Ma_Bp' + CAST(@_i AS CHAR(2)), 'Ten bo phan ' + CAST(@_i AS CHAR(2)))

	SET @_RandomCode = RAND()*10

	INSERT INTO #DMDT(Code, Name)
		VALUES('Ma_Dt' + CAST(@_i AS CHAR(2)), 'Ten doi tuong ' + CAST(@_i AS CHAR(2)))

	INSERT INTO #DMKM(Code, Name)
		VALUES('Ma_Km' + CAST(@_i AS CHAR(2)), 'Ten khoan muc ' + CAST(@_i AS CHAR(2)))

	SET @_i		= @_i + 1
END

SET @_i = 1
WHILE @_i <= 20
BEGIN
	SET @_RandomValue	= (RAND() * 1000 + RAND() * 1000 + RAND() * 1000)
	
	SET @_RandomCode = RAND()*10 
	IF @_RandomCode = 10 SET @_RandomCode = 0
	SET @_Ma_Bp = 'Ma_Bp' + CAST(@_RandomCode AS CHAR(1))
	
	SET @_RandomCode = RAND()*10 
	IF @_RandomCode = 10 SET @_RandomCode = 0
	SET @_Ma_Dt = 'Ma_Dt' + CAST(@_RandomCode AS CHAR(1))

	SET @_RandomCode = RAND()*10 
	IF @_RandomCode = 10 SET @_RandomCode = 0
	SET @_Ma_Km = 'Ma_Km' + CAST(@_RandomCode AS CHAR(1))


	INSERT INTO #ChungTu (So_Ct, Ngay, Dien_Giai, Ma_Bp, Ma_Dt, Ma_Km, Tien)
		VALUES ('So_' + CAST(@_i AS VARCHAR(2)), DATEADD(DD, @_i-1, '20250101'), 'Chung tu so: ' + CAST(@_i AS VARCHAR(2)), @_Ma_Bp, @_Ma_Dt, @_Ma_Km, @_RandomValue)

	SET @_i = @_i + 1
END

-- SELECT * FROM #DMBP
-- SELECT * FROM #DMDT
-- SELECT * FROM #DMKM
-- SELECT * FROM #ChungTu
-------------------------------------
-- Viet chuong trinh de tu dong Nhom theo Ma_Bp hoac Ma_Dt (do lua chon truyen vao)
-- Dong chi tiet la cac chung tu
-- VD: Chon nhom theo Ma_Bp
-- So_Ct____________Dien_Giai_________Ma_Bp________Ma_Dt_________Ma_Km__________Tien
-- _______Ma_Bp1 - Ten bo phan 1______Ma_Bp1___________________________________10000
-- So_Ct1________Chung tu so 1_______Ma_Bp1_______Ma_Dt2______Ma_Km4___________4000
-- So_Ct5________Chung tu so 5_______Ma_Bp1_______Ma_Dt5______Ma_Km6___________6000
-- _______Ma_Bp2 - Ten bo phan 2______Ma_Bp1___________________________________20000
--...................................................................................
--______________Tong cong______________________________________________________30000

IF OBJECT_ID('tempdb..#Data_MaBP') IS NOT NULL
DROP TABLE #Data_MaBP;
SELECT ct.So_Ct, MAX(ct.Dien_Giai) AS Dien_Giai, ct.Ma_Bp, ct.Ma_Dt, ct.Ma_Km, SUM(ct.Tien) AS Tien, 0 AS IsGroup, 1 AS Sort
INTO #Data_MaBP
FROM #ChungTu ct
GROUP BY ct.So_Ct, ct.Ma_Bp, ct.Ma_Dt, ct.Ma_Km
UNION ALL
SELECT '' AS So_Ct, bp.Code + ' - ' + MAX(bp.Name) AS Dien_Giai, bp.Code AS Ma_Bp, '' AS Ma_Dt, '' AS Ma_Km, ISNULL(SUM(ct.Tien), 0) AS Tien, 0 AS IsGroup, 0 AS Sort
FROM #DMBP bp LEFT JOIN #ChungTu ct ON bp.Code = ct.Ma_Bp
GROUP BY bp.Code
UNION ALL
SELECT '' AS So_Ct, N'Tổng cộng' AS Dien_Giai, '' AS Ma_Bp, '' AS Ma_Dt, '' AS Ma_Km, ISNULL(SUM(ct.Tien), 0) AS Tien, 1 AS IsGroup, 2 AS Sort
FROM #ChungTu ct;

IF OBJECT_ID('tempdb..#Data_MaDT') IS NOT NULL
DROP TABLE #Data_MaDT;
SELECT ct.So_Ct, MAX(ct.Dien_Giai) AS Dien_Giai, ct.Ma_Dt, ct.Ma_Bp, ct.Ma_Km, SUM(ct.Tien) AS Tien, 0 AS IsGroup, 1 AS Sort
INTO #Data_MaDT
FROM #ChungTu ct
GROUP BY ct.So_Ct, ct.Ma_Bp, ct.Ma_Dt, ct.Ma_Km
UNION ALL
SELECT '' AS So_Ct, dt.Code + ' - ' + MAX(dt.Name) AS Dien_Giai, dt.Code AS Ma_Dt, '' AS Ma_Bp, '' AS Ma_Km, ISNULL(SUM(ct.Tien), 0) AS Tien, 0 AS IsGroup, 0 AS Sort
FROM #DMDT dt LEFT JOIN #ChungTu ct ON dt.Code = ct.Ma_Dt
GROUP BY dt.Code
UNION ALL
SELECT '' AS So_Ct, N'Tổng cộng' AS Dien_Giai, '' AS Ma_Dt, '' AS Ma_Bp, '' AS Ma_Km, ISNULL(SUM(ct.Tien), 0) AS Tien, 1 AS IsGroup, 2 AS Sort
FROM #ChungTu ct;

DECLARE @_Nhom INT

SET @_Nhom = 2 --1: Ma_Bp, 2: Ma_Dt

IF @_Nhom = 1
BEGIN
	SELECT *
	FROM #Data_MaBP
	ORDER BY IsGroup, Ma_Bp, Sort, Tien;
END
ELSE IF @_Nhom = 2
BEGIN
	SELECT *
	FROM #Data_MaDT
	ORDER BY IsGroup, Ma_Dt, Sort, Tien;
END
ELSE
BEGIN
	PRINT N'Lựa chọn không hợp lệ'
END