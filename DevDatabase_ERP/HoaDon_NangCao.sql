--Cho sẵn dữ liệu như sau:
SET NOCOUNT ON;
IF OBJECT_ID('TempDb..#DMBP') IS NOT NULL DROP TABLE #DMBP;
CREATE TABLE #DMBP (Code VARCHAR(16), Name VARCHAR(32));

IF OBJECT_ID('TempDb..#DMDT') IS NOT NULL DROP TABLE #DMDT
CREATE TABLE #DMDT (Code VARCHAR(16), Name VARCHAR(32));

IF OBJECT_ID('TempDb..#DMKM') IS NOT NULL DROP TABLE #DMKM
CREATE TABLE #DMKM (Code VARCHAR(16), Name VARCHAR(32));

IF OBJECT_ID('TempDb..#DMKHO') IS NOT NULL DROP TABLE #DMKHO
CREATE TABLE #DMKHO (Code VARCHAR(16), Name VARCHAR(32));

IF OBJECT_ID('TempDb..#ChungTu') IS NOT NULL DROP TABLE #ChungTu
CREATE TABLE #ChungTu (So_Ct VARCHAR(10), Dien_Giai VARCHAR(32), Ma_Bp VARCHAR(16), Ma_Dt VARCHAR(16), Ma_Km VARCHAR(16), Ma_Kho VARCHAR(16), Tien NUMERIC(18,0));

DECLARE @_i NUMERIC(18,0), @_RandomCode INT, @_RandomValue NUMERIC(18,0),
		@_Ma_Bp VARCHAR(16), @_Ma_Dt VARCHAR(16), @_Ma_Km VARCHAR(16), @_Ma_Kho VARCHAR(16)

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

	INSERT INTO #DMKHO(Code, Name)
		VALUES('Ma_Kho' + CAST(@_i AS CHAR(2)), 'Ten kho ' + CAST(@_i AS CHAR(2)))

	SET @_i		= @_i + 1
END

SET @_i = 1
WHILE @_i <= 9999
BEGIN
	SET @_RandomValue	= (RAND() * 10000 + RAND() * 10000 + RAND() * 10000)
	
	SET @_RandomCode = RAND()*10 
	IF @_RandomCode = 10 SET @_RandomCode = 0
	SET @_Ma_Bp = 'Ma_Bp' + CAST(@_RandomCode AS CHAR(1))
	
	SET @_RandomCode = RAND()*10 
	IF @_RandomCode = 10 SET @_RandomCode = 0
	SET @_Ma_Dt = 'Ma_Dt' + CAST(@_RandomCode AS CHAR(1))

	SET @_RandomCode = RAND()*10 
	IF @_RandomCode = 10 SET @_RandomCode = 0
	SET @_Ma_Km = 'Ma_Km' + CAST(@_RandomCode AS CHAR(1))

	SET @_RandomCode = RAND()*10 
	IF @_RandomCode = 10 SET @_RandomCode = 0
	SET @_Ma_Kho = 'Ma_Kho' + CAST(@_RandomCode AS CHAR(1))

	INSERT INTO #ChungTu (So_Ct, Dien_Giai, Ma_Bp, Ma_Dt, Ma_Km, Ma_Kho, Tien)
		VALUES ('So_' + CAST(@_i AS VARCHAR(5)), 'Chung tu so: ' + CAST(@_i AS VARCHAR(5)), @_Ma_Bp, @_Ma_Dt, @_Ma_Km, @_Ma_Kho, @_RandomValue)

	SET @_i = @_i + 1
END

SELECT * FROM #DMBP
SELECT * FROM #DMDT
SELECT * FROM #DMKM
SELECT * FROM #ChungTu
SELECT * FROM #DMKHO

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

-- Nâng cao:
-- Cho phép lọc theo Ma_Bp / Ma_Km / Ma_Dt (chọn 1 hoặc nhiều mã)
-- Cho phép lựa chọn nhóm theo Ma_Bp / Ma_Km / Ma_Dt
-- Cho phép nhóm theo nhiều hơn 1 điều kiện
-- VD: Chon nhom theo Ma_Bp
-- So_Ct____________Dien_Giai_________Ma_Bp________Ma_Dt_________Ma_Km _ Ma_Kho__________Tien
-- _______Ma_Bp1 - Ten bo phan 1______Ma_Bp1___________________________________20000
-- _____________________________________________Ma_Dt2_________________________10000
-- So_Ct1________Chung tu so 1_______Ma_Bp1_______Ma_Dt2______Ma_Km4___________4000
-- So_Ct5________Chung tu so 5_______Ma_Bp1_______Ma_Dt2______Ma_Km6___________6000
-- _____________________________________________Ma_Dt5_________________________10000
-- So_Ct8________Chung tu so 8_______Ma_Bp1_______Ma_Dt5______Ma_Km6___________5000
-- So_Ct9________Chung tu so 9_______Ma_Bp1_______Ma_Dt5______Ma_Km6___________5000
-- _______Ma_Bp2 - Ten bo phan 2______Ma_Bp1___________________________________20000
--...................................................................................
--______________Tong cong______________________________________________________30000

DECLARE		@_ListCode			NVARCHAR(MAX)
			, @_StrChiTiet		NVARCHAR(MAX)
			, @_GroupByChiTiet	NVARCHAR(MAX)
			, @_OrderByStr		NVARCHAR(MAX)
			, @_MaxQuantity		INT
			, @_Count			INT
			, @_ColumnList		NVARCHAR(MAX)
			, @_CurColumns		NVARCHAR(MAX)
			, @_Str				NVARCHAR(MAX)


SET @_ListCode = NULL

IF OBJECT_ID ('Tempdb..#Test1') IS NOT NULL DROP TABLE #Test1
CREATE TABLE #Test1
	(
		Code	VARCHAR(16),
		EndName VARCHAR(8),
		Level	INT IDENTITY(1,1)
	)
IF @_ListCode IS NOT NULL AND LEN(@_ListCode) > 0
BEGIN
INSERT INTO #Test1 (Code)
SELECT VALUE
FROM STRING_SPLIT(@_ListCode, ',')
END
ELSE IF @_ListCode IS NULL OR @_ListCode = ''
BEGIN
SET @_ListCode = 'Ma_Bp,Ma_Dt,Ma_Km,Ma_Kho'
INSERT INTO #Test1 (Code)
SELECT VALUE
FROM STRING_SPLIT(@_ListCode, ',')
END

UPDATE #Test1 
SET EndName = UPPER(RIGHT(Code, LEN(Code) - CHARINDEX('_', Code)))
SET @_MaxQuantity = (SELECT MAX(Level) FROM #Test1)

--SELECT * FROM #Test1
SET @_ColumnList = ''
SET @_GroupByChiTiet = ''
SET @_OrderByStr = 'ORDER BY IsGroup'
SET @_Count = 1
WHILE @_Count <= @_MaxQuantity
BEGIN
	SET @_CurColumns = (SELECT Code FROM #Test1 WHERE Level = @_Count)
	SET @_ColumnList = @_ColumnList + 'ct.'+ @_CurColumns
	SET @_GroupByChiTiet = @_GroupByChiTiet + 'ct.' + @_CurColumns
	SET @_OrderByStr = @_OrderByStr + ', ct.' + @_CurColumns

	IF @_Count < @_MaxQuantity
	BEGIN
		SET @_ColumnList = @_ColumnList + ', '
	SET @_GroupByChiTiet = @_GroupByChiTiet + ', '
	END
	SET @_Count = @_Count + 1
END

SET @_StrChiTiet = 'SELECT ct.So_Ct AS So_Ct, ISNULL(MAX(ct.Dien_Giai), '''') AS Dien_Giai,
					'+@_ColumnList+', 
					SUM(ct.Tien) AS Tien,
					0 AS IsGroup
					FROM #ChungTu ct
					GROUP BY ct.So_Ct, '+@_GroupByChiTiet+''

--PRINT @_StrChiTiet

--Buoc 2

DECLARE		@_StrDetail			NVARCHAR(MAX)
			, @_StrFinal		NVARCHAR(MAX)
			, @_CurLevel		INT
			, @_SelectList		NVARCHAR(MAX)
			, @_FromJoin		NVARCHAR(MAX)
			, @_GroupByMa		NVARCHAR(MAX)
			, @_ColCount		INT

SET @_StrFinal = ''
SET @_Count = 1
WHILE @_Count <= @_MaxQuantity
BEGIN
	SET @_CurLevel = @_Count	
	SET @_SelectList = ''''' AS So_Ct, '+(SELECT EndName FROM #Test1 WHERE Level = @_CurLevel)+'.Code + '' - '' 
		+ ISNULL(MAX('+(SELECT EndName FROM #Test1 WHERE Level = @_CurLevel)+'.Name), '''') AS Dien_Giai, '
	SET @_ColCount = 1
	WHILE @_ColCount <= @_MaxQuantity
	BEGIN
		IF @_ColCount <= @_CurLevel
		BEGIN
			SET @_SelectList = @_SelectList + ''+(SELECT EndName FROM #Test1 WHERE Level = @_ColCount)+'.Code AS '+(SELECT Code FROM #Test1 WHERE Level = @_ColCount)+', '
		END
		ELSE
		BEGIN
			SET @_SelectList = @_SelectList + ''''' AS '+(SELECT Code FROM #Test1 WHERE Level = @_ColCount)+', '
		END
		SET @_ColCount = @_ColCount + 1
	END
	SET @_SelectList = @_SelectList + ' SUM(ct.Tien) AS Tien, 0 AS IsGroup'
	SET @_FromJoin = ' FROM #ChungTu ct '
	SET @_ColCount = 1
	WHILE @_ColCount <= @_CurLevel
	BEGIN
		SET @_FromJoin = @_FromJoin + ' LEFT JOIN #DM'+(SELECT EndName FROM #Test1 WHERE Level = @_ColCount)+' '+(SELECT EndName FROM #Test1 WHERE Level = @_ColCount)+' ON 
							 ct.'+(SELECT Code FROM #Test1 WHERE Level = @_ColCount)+' = '+(SELECT EndName FROM #Test1 WHERE Level = @_ColCount)+'.Code'

		SET @_ColCount = @_ColCount + 1
	END
	SET @_GroupByMa = ' GROUP BY '
	SET @_ColCount = 1
	WHILE @_ColCount <= @_CurLevel
	BEGIN
		SET @_GroupByMa = @_GroupByMa +(SELECT EndName FROM #Test1 WHERE Level = @_ColCount)+'.Code'

		IF @_ColCount < @_CurLevel
		BEGIN
			SET @_GroupByMa = @_GroupByMa + ', '
		END
		SET @_ColCount = @_ColCount + 1
	END
	SET @_StrDetail = ' UNION ALL SELECT ' + @_SelectList +' '+ @_FromJoin +' '+ @_GroupByMa
	SET @_StrFinal = @_StrFinal + @_StrDetail

	SET @_Count = @_Count + 1
	--PRINT @_StrDetail
END

--PRINT @_StrFinal
DECLARE @_Tong NVARCHAR(32)
SET @_Tong = N'Tổng cộng'
SET @_StrFinal = @_StrFinal + ' UNION ALL SELECT '''' AS So_Ct, N'''+@_Tong+''' AS Dien_Giai, '
SET @_Count = 1
WHILE @_Count <= @_MaxQuantity
BEGIN
	SET @_StrFinal = @_StrFinal + ''''' AS '+(SELECT Code FROM #Test1 WHERE Level = @_Count)+', '
	SET @_Count = @_Count + 1
END
SET @_StrFinal = @_StrFinal + 'SUM(ct.Tien) AS Tien, 1 AS IsGroup FROM #ChungTu ct '

SET @_Str = @_StrChiTiet + @_StrFinal + @_OrderByStr

EXEC sp_executesql @_Str
--PRINT @_Str
