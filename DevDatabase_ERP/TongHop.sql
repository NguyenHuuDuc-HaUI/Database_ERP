GO
USE master
IF EXISTS(SELECT * FROM sys.sysdatabases WHERE name='SvThucTap')
	DROP DATABASE SvThucTap


GO
USE master
CREATE DATABASE [SvThucTap]
 CONTAINMENT = NONE
 ON  PRIMARY 
( NAME = N'SvThucTap', FILENAME = N'E:\BRAVO\Intern_Bravo\Training_T1.2025\Code\Buoi_1\SvThucTap.mdf' , SIZE = 8192KB , FILEGROWTH = 65536KB )
 LOG ON 
( NAME = N'SvThucTap_log', FILENAME = N'E:\BRAVO\Intern_Bravo\Training_T1.2025\Code\Buoi_1\SvThucTap_log.ldf' , SIZE = 8192KB , FILEGROWTH = 65536KB )

GO
USE SvThucTap


GO
IF EXISTS(SELECT * FROM sys.tables WHERE name='DmVt')
	DROP TABLE DmVt
GO
CREATE TABLE DmVt(
	MaVt NVARCHAR(16) NOT NULL DEFAULT ''
	,TenVt NVARCHAR(96) NOT NULL DEFAULT ''
	,Dvt NVARCHAR(10) NOT NULL DEFAULT ''
	,LoaiVt INT NOT NULL DEFAULT 1
	,DinhChi INT NOT NULL DEFAULT 0
 CONSTRAINT PK_DmVt PRIMARY KEY CLUSTERED 
(
	MaVt ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]


GO
IF EXISTS(SELECT * FROM sys.tables WHERE name='DmDt')
	DROP TABLE DmDt
GO
CREATE TABLE DmDt(
	MaDt NVARCHAR(16) NOT NULL DEFAULT ''
	,TenDt NVARCHAR(96) NOT NULL DEFAULT ''
	,DiaChi NVARCHAR(192) NOT NULL DEFAULT ''
	,LoaiDt INT NOT NULL DEFAULT 1
	,DinhChi INT NOT NULL DEFAULT 0
	,NgayBd DATETIME NULL
	,NgayKt DATETIME NULL
 CONSTRAINT PK_DmDt PRIMARY KEY CLUSTERED 
(
	MaDt ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]


GO
IF EXISTS(SELECT * FROM sys.tables WHERE name='Ct')
	DROP TABLE Ct
GO
CREATE TABLE Ct(
	SoCt NVARCHAR(10) NOT NULL DEFAULT ''
	,NgayCt DATETIME NOT NULL
	,MaDt NVARCHAR(16) NOT NULL DEFAULT ''
	,LoaiCt INT NOT NULL DEFAULT 0
	,DienGiai NVARCHAR(256) NOT NULL DEFAULT ''
	,DinhChi INT NOT NULL DEFAULT 0
 CONSTRAINT PK_Ct PRIMARY KEY CLUSTERED 
(
	SoCt ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]


GO
IF EXISTS(SELECT * FROM sys.tables WHERE name='CtCt')
	DROP TABLE CtCt
GO
CREATE TABLE dbo.CtCt(
	SoCt NVARCHAR(10) NOT NULL DEFAULT ''
	,MaVt NVARCHAR(16) NOT NULL DEFAULT ''
	,SoLuong NUMERIC(15,3) NOT NULL DEFAULT 0
	,DonGia NUMERIC(15,5) NOT NULL DEFAULT 0
	,Tien NUMERIC(18,2) NOT NULL DEFAULT 0
) ON [PRIMARY]


GO
IF EXISTS(SELECT * FROM sys.tables WHERE name='TonDau')
	DROP TABLE TonDau
GO
CREATE TABLE TonDau(
	MaVt NVARCHAR(16) NOT NULL DEFAULT ''
	,SoLuong NUMERIC(15,3) NOT NULL DEFAULT 0
	,Tien NUMERIC(18,2) NOT NULL DEFAULT 0
) ON [PRIMARY]

GO
GO
SELECT * FROM dbo.DmVt
SELECT * FROM dbo.DmDt
SELECT * FROM dbo.TonDau
SELECT * FROM dbo.Ct
SELECT * FROM dbo.CtCt

-------TỔNG HỢP BÀI TẬP---------------
------Buổi 2------
--Bài 1: 
SELECT Ct.SoCt, Ct.NgayCt,DmVt.MaVt, DmVt.TenVt, CtCt.SoLuong
FROM Ct INNER JOIN CtCt ON Ct.SoCt = CtCt.SoCt
		INNER JOIN DmVt ON CtCt.MaVt = DmVt.MaVt;
--Bài 2: ngày xuất gần nhất của chứng từ nhập tương ứng theo từng vật tư
--ct1: chứng từ nhập, ct2: chứng từ xuất
--Cách 1:
SELECT Nhap.NgayCtNhap, Nhap.MaVt, Xuat.NgayCtXuat
FROM	(SELECT NgayCt AS NgayCtNhap, MaVt
		FROM Ct INNER JOIN CtCt ON Ct.SoCt = CtCt.SoCt
		WHERE LoaiCt = 0) AS Nhap
		OUTER APPLY	(SELECT TOP 1 MaVt, NgayCt AS NgayCtXuat
					FROM Ct INNER JOIN CtCt ON Ct.SoCt = CtCt.SoCt
					WHERE LoaiCt = 1 AND Nhap.MaVt = MaVt AND NgayCtNhap < NgayCt
					ORDER BY Ct.NgayCt DESC) AS Xuat
ORDER BY MaVt

--Cách 2:
SELECT ct_nhap.NgayCt AS NgayCtNhap, ctct_nhap.MaVt,	(SELECT TOP 1 Ct.NgayCt
														FROM Ct INNER JOIN CtCt ON Ct.SoCt = CtCt.SoCt
														WHERE Ct.LoaiCt = 1 AND CtCt.MaVt = ctct_nhap.MaVt
														AND Ct.NgayCt > ct_nhap.NgayCt) AS NgayCtXuat
FROM Ct ct_nhap INNER JOIN CtCt ctct_nhap ON ct_nhap.SoCt = ctct_nhap.SoCt
WHERE ct_nhap.LoaiCt = 0
ORDER BY ctct_nhap.MaVt;

--Bài 3:
SELECT ctct.MaVt, ct.SoCt, ct.NgayCt, 
	COUNT(CASE WHEN ct.LoaiCt = 0 THEN 1 END) AS SoLuongNhap, --đếm số lượng nhập theo điều kiện loại ct = 0
    COUNT(CASE WHEN ct.LoaiCt = 1 THEN 1 END) AS SoLuongXuat --đếm số lượng xuất theo điều kiện loại ct = 1
FROM Ct ct INNER JOIN CtCt ctct ON ct.SoCt = ctct.SoCt
GROUP BY ctct.MaVt, ct.SoCt, ct.NgayCt
ORDER BY ct.SoCt;

------Buổi 3------
--Bài 1: Hiển thị thông tin bảng chi tiết chứng từ với những vật tư có số lượng không phải là số nguyên
--Cách 1: Kiểm tra số nguyên bằng chia lấy dư
USE SvThucTap
SELECT * 
FROM CtCt
WHERE SoLuong %1 <> 0;
--Cách 2: kiểm tra bằng FLOOR và CEILING
SELECT * 
FROM CtCt
WHERE FLOOR(SoLuong) <> CEILING(SoLuong);
--Cách 3: kiểm tra bằng cách chuyển về kiểu INT, nếu trừ đi phần nguyên <> 0 => không là số nguyên
SELECT * 
FROM CtCt
WHERE ABS(SoLuong - CAST(SoLuong AS INT)) <> 0
--Cách 4: dùng ROUND()
SELECT * 
FROM CtCt
WHERE SoLuong != ROUND(SoLuong, 0);

--Bài 2:Hiển thị MaVt, MaVt đầy đủ (có dấu gạch ngang là tên vật tư) và độ rộng của mã vật tư đầy đủ
SELECT MaVt, MaVt + '-' + TenVt AS MaVt_DayDu, LEN(MaVt + '-' + TenVt) AS DoRong
FROM DmVt

--Bài 3: Cho một chuỗi họ và tên. Viết script T-SQL để lấy tên đệm, tên, họ

--Họ
DECLARE @HoVaTen NVARCHAR(128) = N'Nguyễn Hữu Đức'
DECLARE @ViTriDauTien INT = CHARINDEX(' ', @HoVaTen) -- xác định vị trí tách họ
DECLARE @Ho NVARCHAR(32) = LEFT(@HoVaTen, @ViTriDauTien - 1)

--Tên
DECLARE @chuoiNguoc NVARCHAR(128) = REVERSE(@HoVaTen) -- đảo ngược chuỗi họ tên 
DECLARE @ViTriCuoiCung INT = CHARINDEX(' ', @chuoiNguoc) -- xác định vị trí tách tên
DECLARE @Ten NVARCHAR(32) = RIGHT(@HoVaTen, @ViTriCuoiCung - 1)

--Tên đệm
DECLARE @TenDem NVARCHAR(128)
--lấy tên đệm từ vị trí dấu cách đầu tiên + 1 = độ dài chuỗi "họ và tên" - độ dài chuỗi "họ" - độ dài chuỗi "tên"
SET @TenDem = SUBSTRING(@HoVaTen, @ViTriDauTien + 1, LEN(@HoVaTen) - @ViTriDauTien - @ViTriCuoiCung)
SELECT @HoVaTen AS HoVaTen, @Ho AS Ho, @TenDem AS TenDem, @Ten AS Ten

--Bài 4: Cho chuỗi @_A, cắt ký tự chuỗi @_A để hiển thị dữ liệu theo từng dòng, cắt ký tự (không dùng vòng lặp)
DECLARE @_A NVARCHAR(32)
SET @_A = N'Bố, Mẹ, Anh, Chị'
SELECT TRIM(VALUE) AS Ten 
FROM STRING_SPLIT(@_A, ',')

--Bài 5: Hiển thị DMVT mà có tên vật tư trong chuỗi danh sách @_List_Ten_VT = 'Sắt,Nhôm,Đồng'
DECLARE @_List_Ten_VT NVARCHAR(32) = N'Sắt,Nhôm,Đồng'
SELECT *
FROM DmVt
WHERE TenVt IN (SELECT VALUE --tách chuỗi tên vật tư
				FROM STRING_SPLIT(@_List_Ten_VT, ','))

--Bài 6: Cho 1 chuỗi cách nhau nhiều dấu cách: "Nguyễn du  Thúy    Kiều". 
--Viết câu lệnh SQL để chuẩn lại chuỗi này các từ cách nhau 1 dấu cách (không dùng vòng lặp)
DECLARE @TenBai6 NVARCHAR(128) = N'Nguyễn du   Thúy      Kiều'
SET @TenBai6 = TRIM(@TenBai6)
SET @TenBai6 = REPLACE(@TenBai6, ' ', '<>') --thay các ký tự cách thành 2 ký tự <>
SET @TenBai6 = REPLACE(@TenBai6, '><', '') --thay các ký tự >< thành ký tự rỗng
SET @TenBai6 = REPLACE(@TenBai6, '<>', ' ') -- thay các ký tự <> thành ký tự cách
SELECT @TenBai6 AS Ten

--Bài 7: Hiển thị ký tự đầu tiên của từng chữ viết hoa và ký tự khác viết thường trong chuỗi tên
-- 'Hải hòa vinH lê nguyên quang' (không dùng vòng lặp)
DECLARE @TenBai7 NVARCHAR(128) = N'Hải hòa vinH lê nguyên quang'
--Tách các tên trong chuỗi
SELECT VALUE AS Ten
FROM STRING_SPLIT(@TenBai7, ' ');
--cách 1: viết hoa ký tự đầu và viết thường các ký tự sau đó
SELECT UPPER(LEFT(VALUE, 1)) + LOWER(SUBSTRING(VALUE, 2, LEN(VALUE) - 1)) AS Ten
FROM STRING_SPLIT(@TenBai7, ' ');
--ghép chuỗi
SELECT STRING_AGG(UPPER(LEFT(value, 1)) + LOWER(SUBSTRING(value, 2, LEN(value))), ' ') 
    AS ChuoiTen
FROM STRING_SPLIT(@TenBai7, ' ');

------Buổi 4------
--Bài 1: Hiển thị các chứng từ phiếu xuất có phát sinh từ ngày hiện tại đến 60 ngày trở về trước gồm SoCt, NgayCt, LoaiCt
USE SvThucTap
DECLARE @ngayCt DATETIME
SET @ngayCt = DATEADD(DD, -60, GETDATE())

SELECT SoCt, NgayCt, LoaiCt
FROM Ct 
WHERE LoaiCt = 1 AND NgayCt BETWEEN @ngayCt AND GETDATE()

--Bài 2: Hiển thị ngày đầu quý và ngày cuối quý của quý hiện tại
DECLARE @QuyHienTai INT
SET @QuyHienTai = DATEDIFF(QQ, 0, GETDATE()) --tính số quý từ ngày đầu tiên (1900-01-01) đến ngày hiện tại

SELECT DATEADD(QQ, @QuyHienTai, 0) AS NgayDauQuy;
SELECT DATEADD(DD, -1, DATEADD(QQ, @QuyHienTai + 1, 0)) AS NgayCuoiQuy;

--Bài 3: Hiển thị các phiếu được bán vào thứ 6 ngày 13
SET LANGUAGE us_english

SELECT Ct.*
FROM Ct
WHERE LoaiCt = 1 AND DAY(NgayCt) = 13 AND DATENAME(DW, NgayCt) = 'Friday'

--Bài 4: Sử dụng các hàm ngày tháng để hiển thị thông tin của bảng Ct thêm cột tháng, quý, năm 
--được tính từ ngày cột Ngày chứng từ
SELECT Ct.*, MONTH(NgayCt) AS Thang, DATEPART(QQ, NgayCt) AS Quy, YEAR(NgayCt) AS Nam
FROM Ct

--Bài 5: Hiển thị ngày đầu tháng, cuối tháng của ngày hiện tại và hiển thị cùng kỳ năm ngoái 
--của ngày đầu tháng, cuối tháng vừa tính được
-- Khai báo biến
DECLARE @ngayDauThang DATETIME,
        @ngayCuoiThang DATETIME,
        @ngayDauThangNamNgoai DATETIME,
        @ngayCuoiThangNamNgoai DATETIME

--Gán cách 1: Xác định ngày đầu tháng hiện tại
SET @ngayDauThang = DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1)
-- Xác định ngày cuối tháng hiện tại
SET @ngayCuoiThang = DATEADD(DAY, -1, DATEADD(MONTH, 1, @ngayDauThang))
-- Xác định ngày đầu tháng cùng kỳ năm ngoái
SET @ngayDauThangNamNgoai = DATEFROMPARTS(YEAR(GETDATE()) - 1, MONTH(GETDATE()), 1)
-- Xác định ngày cuối tháng cùng kỳ năm ngoái
SET @ngayCuoiThangNamNgoai = DATEADD(DAY, -1, DATEADD(MONTH, 1, @ngayDauThangNamNgoai))

--Gán cách 2: Gán nhiều biến cùng 1 lúc
SELECT @ngayDauThang = DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1),
	@ngayCuoiThang = DATEADD(DAY, -1, DATEADD(MONTH, 1, @ngayDauThang)),
	@ngayDauThangNamNgoai = DATEFROMPARTS(YEAR(GETDATE()) - 1, MONTH(GETDATE()), 1),
	@ngayCuoiThangNamNgoai = DATEADD(DAY, -1, DATEADD(MONTH, 1, @ngayDauThangNamNgoai))

-- Truy vấn kết quả
SELECT @ngayDauThang AS NgayDauThang,
       @ngayCuoiThang AS NgayCuoiThang,
       @ngayDauThangNamNgoai AS NgayDauThangNamNgoai,
       @ngayCuoiThangNamNgoai AS NgayCuoiThangNamNgoai;

------Buổi 5------
USE SvThucTap
--Bài 1: Hiển thị tổng số lượng vật tư được bán ra trong tháng 08/2020
DECLARE @ThangB1 INT = 8;
DECLARE @NamB1 INT = 2020;

SELECT CtCt.MaVt, SUM(CtCt.SoLuong) AS TongSL
FROM Ct INNER JOIN CtCt ON Ct.SoCt = CtCt.SoCt
WHERE Ct.LoaiCt = 1 
		AND Ct.NgayCt >= DATEFROMPARTS(@NamB1, @ThangB1, 1) 
		AND Ct.NgayCt < DATEFROMPARTS(@NamB1, @ThangB1 + 1, 1)
GROUP BY CtCt.MaVt;


--Bài 2: Hiển thị tổng số lượng vật tư tương ứng với từng khách hàng được bán ra trong tháng 8/2020
DECLARE @ThangB2 INT = 8;
DECLARE @NamB2 INT = 2020;

SELECT CtCt.MaVt, Ct.MaDt, SUM(CtCt.SoLuong) AS TongSL
FROM Ct 
INNER JOIN CtCt ON Ct.SoCt = CtCt.SoCt
WHERE Ct.LoaiCt = 1 
AND Ct.NgayCt >= DATEFROMPARTS(@NamB2, @ThangB2, 1) 
AND Ct.NgayCt < DATEFROMPARTS(@NamB2, @ThangB2 + 1, 1)
GROUP BY CtCt.MaVt, Ct.MaDt;

--Bài 3: Hiển thị thông tin vật tư, tổng tiền của vật tư những vật tư có tổng tiền bán lớn hơn 3000 trong tháng bất kỳ truyền vào
DECLARE @thang INT = 6, @nam INT = 2024;

SELECT CtCt.MaVt, SUM(CtCt.SoLuong * CtCt.DonGia) AS TongTien
FROM CtCt 
INNER JOIN Ct ON CtCt.SoCt = Ct.SoCt
WHERE Ct.NgayCt >= DATEFROMPARTS(@nam, @thang, 1) 
AND Ct.NgayCt < DATEFROMPARTS(@nam, @thang + 1, 1)
GROUP BY CtCt.MaVt
HAVING SUM(CtCt.SoLuong * CtCt.DonGia) > 3000;

--Bài 4: Hiển thị 10 KH có địa chỉ ở Hà Nội
SELECT TOP 10 *
FROM DmDt
WHERE DiaChi LIKE N'%Hà Nội%'

--Bài 5: Hiển thị tổng số lượng của từng vật được bán trong từng tháng của năm 2021
-- Tạo bảng danh sách các tháng
WITH Months AS (
	-- toàn bộ nối với nhau bằng UNION ALL để tạo ra 1 tập hợp giá trị
    SELECT 1 AS Thang UNION ALL
    SELECT 2 UNION ALL
    SELECT 3 UNION ALL
    SELECT 4 UNION ALL
    SELECT 5 UNION ALL
    SELECT 6 UNION ALL
    SELECT 7 UNION ALL
    SELECT 8 UNION ALL
    SELECT 9 UNION ALL
    SELECT 10 UNION ALL
    SELECT 11 UNION ALL
    SELECT 12
),
--Lấy danh sách các vật tư trong CtCt
VatTu AS (
    SELECT DISTINCT MaVt --lấy các MaVt khác nhau
    FROM CtCt

),
-- Tổng hợp số lượng bán ra và ghép với danh sách vật tư và tháng
TongHop AS (
    SELECT CtCt.MaVt, MONTH(Ct.NgayCt) AS Thang, SUM(CtCt.SoLuong) AS TongSoLuong
    FROM Ct
    JOIN CtCt ON Ct.SoCt = CtCt.SoCt
    WHERE ct.LoaiCt = 1 AND YEAR(ct.NgayCt) = 2024
    GROUP BY CtCt.MaVt, MONTH(Ct.NgayCt)
)

--Truy vấn lấy ra các dữ liệu cần thiết từ các bảng ảo đã tạo
SELECT VatTu.MaVt, Months.Thang, ISNULL(TongHop.TongSoLuong, 0) AS TongSoLuong --nếu không có dữ liệu (NULL) thì in ra 0
FROM VatTu
CROSS JOIN Months --kết hợp mỗi mã vật tư với 12 tháng
LEFT JOIN TongHop ON TongHop.MaVt = VatTu.MaVt AND TongHop.Thang = Months.Thang
ORDER BY VatTu.MaVt, Months.Thang

--Cách 2: 
SELECT CtCt.MaVt, MONTH(Ct.NgayCt) AS Thang, SUM(CtCt.SoLuong * CtCt.DonGia) AS TongSoLuong
FROM CtCt INNER JOIN Ct ON CtCt.SoCt = Ct.SoCt
WHERE Ct.LoaiCt = 1 AND YEAR(Ct.NgayCt) = 2024
GROUP BY CtCt.MaVt, MONTH(Ct.NgayCt)
HAVING SUM(CtCt.SoLuong * CtCt.DonGia) > 3000
ORDER BY CtCt.MaVt, Thang

------Buổi 6------
--Bài 1: Hiển thị thông tin những chứng từ, sắp xếp theo thứ tự NgayCt tăng dần, SoCt giảm dần.
--Phần bôi đậm được sắp xếp theo thứ tự tăng dần
USE SvThucTap
--CÁCH 1: Dùng bảng tạm
--Cập nhật dữ liệu của các chứng từ cần thiết cho bảng tạm
DROP TABLE IF EXISTS #Buoi6_Bt1 --xóa bảng tạm nếu đã tồn tại
SELECT	NULLIF(Ct.NgayCt, '1900-01-01') AS NgayCt, Ct.SoCt, 
		Ct.DienGiai AS Dien_giai, DmVt.MaVt, DmVt.TenVt, CtCt.Tien, Ct.MaDt
INTO #Buoi6_Bt1
FROM Ct LEFT JOIN CtCt ON Ct.SoCt = CtCt.SoCt
		LEFT JOIN DmVt ON CtCt.MaVt = DmVt.MaVt

--Thêm dòng tổng hợp vào bảng tạm theo mã đối tượng + tên đối tượng và tính tổng tiền
INSERT INTO #Buoi6_Bt1 (NgayCt, SoCt, Dien_giai, MaVt, TenVt, Tien, MaDt)
	SELECT NULL, '', b.MaDt + ': ' + ISNULL(MAX(d.TenDt), '') AS Dien_giai, '', '', SUM(b.Tien), b.MaDt
	FROM #Buoi6_Bt1 b LEFT JOIN DmDt d ON b.MaDt = d.MaDt
	GROUP BY b.MaDt

--Hiển thị dữ liệu và sắp xếp theo ngày ct tăng dần, số ct giảm dần
SELECT * FROM #Buoi6_Bt1
ORDER BY MaDt, NgayCt, SoCt DESC

--CÁCH 2: Sử dụng UNION ALL
--Cập nhật dữ liệu của các chứng từ cần thiết
SELECT Ct.NgayCt, Ct.SoCt, Ct.DienGiai AS Dien_giai, DmVt.MaVt, DmVt.TenVt, CtCt.Tien, Ct.MaDt
FROM Ct LEFT JOIN CtCt ON Ct.SoCt = CtCt.SoCt
		LEFT JOIN DmVt ON CtCt.MaVt = DmVt.MaVt
--Thêm dòng tổng hợp theo mã đối tượng + tên đối tượng và tổng cộng tiền
UNION ALL
SELECT NULL AS NgayCt, '', Ct.MaDt + ': ' + ISNULL(MAX(DmDt.TenDt), '') AS Dien_giai, '', '', SUM(CtCt.Tien), Ct.MaDt
FROM Ct LEFT JOIN DmDt ON Ct.MaDt = DmDt.MaDt
		LEFT JOIN CtCt ON Ct.SoCt = CtCt.SoCt
GROUP BY Ct.MaDt
ORDER BY Ct.MaDt, Ct.NgayCt, Ct.SoCt DESC

--Bài 2: Hiển thị báo cáo nhập xuất tồn
--Cách 1:
--Tạo bảng tạm và thêm dữ liệu tồn đầu
DROP TABLE IF EXISTS #Buoi6_Bt2 --xóa bảng tạm nếu đã tồn tại
SELECT MaVt, SUM(SoLuong) AS TonDau, 0 AS SL_Nhap, 0 AS SL_Xuat
INTO #Buoi6_Bt2
FROM TonDau
GROUP BY MaVt

--Cập nhật dữ liệu SL nhập và SL xuất theo loại chứng từ
INSERT INTO #Buoi6_Bt2 (MaVt, TonDau, SL_Nhap, SL_Xuat)
SELECT CtCt.MaVt, 0 AS TonDau,
		SUM(CASE WHEN Ct.LoaiCt = 0 THEN CtCt.SoLuong ELSE 0 END) AS SL_Nhap,
		SUM(CASE WHEN Ct.LoaiCt = 1 THEN CtCt.SoLuong ELSE 0 END) AS SL_Xuat
FROM Ct LEFT JOIN CtCt ON Ct.SoCt = CtCt.SoCt
GROUP BY CtCt.MaVt

--Cập nhật dữ liệu tồn cuối = tồn đầu + SL nhập - SL xuất
SELECT	W.MaVt, DmVt.TenVt AS TenVt, 
		SUM(W.TonDau) AS TonDau, 
		SUM(W.SL_Nhap) AS SL_Nhap, 
		SUM(W.SL_Xuat) AS SL_Xuat,
		SUM(W.TonDau) + SUM(W.SL_Nhap) - SUM(W.SL_Xuat) AS TonCuoi
FROM #Buoi6_Bt2 AS W INNER JOIN DmVt ON W.MaVt = DmVt.MaVt
GROUP BY W.MaVt, DmVt.TenVt
--Thêm dòng tổng cộng
UNION ALL
SELECT	'' AS MaVt, N'Tổng cộng' AS TenVt, 
		SUM(W.TonDau) AS TonDau, 
		SUM(W.SL_Nhap) AS SL_Nhap, 
		SUM(W.SL_Xuat) AS SL_Xuat,
		SUM(W.TonDau) + SUM(W.SL_Nhap) - SUM(W.SL_Xuat) AS TonCuoi
FROM #Buoi6_Bt2 AS W

--Cách 2:
SELECT MaVt, ISNULL(TenVt, N'Tổng cộng') AS TenVt, SUM(TonDau) AS TonDau, SUM(SL_Nhap) AS SL_Nhap, SUM(SL_Xuat) AS SL_Xuat, 
		SUM(TonDau) + SUM(SL_Nhap) - SUM(SL_Xuat) AS TonCuoi
FROM 
		(SELECT DmVt.MaVt, DmVt.TenVt, TonDau.SoLuong AS TonDau, 0 AS SL_Nhap, 0 AS SL_Xuat
		FROM TonDau LEFT JOIN DmVt ON TonDau.MaVt = DmVt.MaVt
		UNION ALL
		SELECT DmVt.MaVt, DmVt.TenVt, 0 AS TonDau,
				CASE WHEN Ct.LoaiCt = 0 THEN CtCt.SoLuong ELSE 0 END AS SL_Nhap,
				CASE WHEN Ct.LoaiCt = 1 THEN CtCt.SoLuong ELSE 0 END AS SL_Xuat
		FROM CtCt LEFT JOIN DmVt ON CtCt.MaVt = DmVt.MaVt
					LEFT JOIN Ct ON CtCt.SoCt = Ct.SoCt) AS NhapXuatTon
GROUP BY GROUPING SETS((MaVt, TenVt), ())

------Buổi 7-8------
----Bài tập PIVOT----
--Dữ liệu database
IF OBJECT_ID('Tempdb..#Tmp') IS NOT NULL DROP TABLE #Tmp
SELECT 1 AS ProductId, 'CUS001' AS CustomerCode, 2 AS Quantity, 100000 AS Amount
INTO #Tmp
UNION ALL
SELECT 2 AS ProductId, 'CUS004' AS CustomerCode, 1 AS Quantity, 200000 AS Amount
UNION ALL
SELECT 3 AS ProductId, 'CUS003' AS CustomerCode, 5 AS Quantity, 1000000 AS Amount
UNION ALL
SELECT 4 AS ProductId, 'CUS001' AS CustomerCode, 6 AS Quantity, 500000 AS Amount
UNION ALL
SELECT 5 AS ProductId, 'CUS002' AS CustomerCode, 2 AS Quantity, 100000 AS Amount
UNION ALL
SELECT 4 AS ProductId, 'CUS003' AS CustomerCode, 2 AS Quantity, 300000 AS Amount
UNION ALL
SELECT 1 AS ProductId, 'CUS003' AS CustomerCode, 3 AS Quantity, 400000 AS Amount
SELECT * FROM #Tmp

--Bài 1: Viết câu lệnh Pivot ProductId
SELECT *
FROM #Tmp
PIVOT
(
SUM(AMOUNT)
FOR ProductId IN ([1],[2],[3],[4],[5])
)
AS PV_1

--Bài 2: Viết câu lệnh để pivot theo ProductId nhóm theo CustomerCode
SELECT CustomerCode, [1], [2], [3], [4], [5]
FROM (
		SELECT CustomerCode, ProductId, Amount
		FROM #Tmp) AS SourceTable
PIVOT
(
	SUM(AMOUNT)
	FOR ProductId IN ([1],[2],[3],[4],[5])
) AS PV_2

--Bài 3: Xử lý kết quả hiển thị sau không còn NULL
SELECT CustomerCode,
		ISNULL([1], 0) AS [1], 
		ISNULL([2], 0) AS [2], 
		ISNULL([3], 0) AS [3], 
		ISNULL([4], 0) AS [4], 
		ISNULL([5], 0) AS [5]
FROM (
		SELECT CustomerCode, ProductId, Amount
		FROM #Tmp) AS SourceTable
PIVOT
(
	SUM(AMOUNT)
	FOR ProductId IN ([1],[2],[3],[4],[5])
) AS PV_3

--Bài 4: Xử lý động các cột theo dữ liệu phát sinh
SELECT * FROM #Tmp
DECLARE @_Columns4 NVARCHAR(MAX), --chuỗi động chứa danh sách các ProductId
		@_Str4 NVARCHAR(MAX) --chuỗi truy vấn
SET @_Columns4 = ''

-- Tạo danh sách cột động với STRING_AGG
SELECT @_Columns4 = STRING_AGG(QUOTENAME(ProductId), ',') --sử dụng QUOTENAME để đưa ProductId vào dấu [] để tránh lỗi, 
--ghép các chuỗi cột ProductId lại với nhau bởi dấu ,
FROM (
		SELECT DISTINCT ProductId --lấy các ProductId duy nhất trong bảng
		FROM #Tmp) AS T
-- Tạo truy vấn PIVOT động
SET @_Str4 = '
SELECT CustomerCode, ' + @_Columns4 + '
FROM (
    SELECT CustomerCode, ProductId, Amount
    FROM #Tmp
) AS SourceTable
PIVOT (
    SUM(Amount) FOR ProductId IN (' + @_Columns4 + ')
) AS PV_4'
-- Thực thi truy vấn động
EXEC sp_executesql @_Str4

--Bài 5: Viết câu lệnh pivot số lượng và tiền lên thành cột theo mã khách hàng:
--ProductId, SL_CUS001, Tien_CUS001, SL_CUS002, Tien_CUS002,...
--Cách 1: Sử dụng CASE WHEN
DECLARE @_Columns5 NVARCHAR(MAX), @_Str5 NVARCHAR(MAX)
-- Tạo danh sách cột động (SL_CUSxxx và Tien_CUSxxx)
SELECT @_Columns5 = STRING_AGG(
    'SUM(CASE WHEN CustomerCode = ' + '''' + CustomerCode + '''' + ' THEN Quantity END) AS SL_' + CustomerCode + ',
     SUM(CASE WHEN CustomerCode = ' + '''' + CustomerCode + '''' + ' THEN Amount END) AS Tien_' + CustomerCode, ', ')
FROM (
	SELECT DISTINCT CustomerCode 
	FROM #Tmp) AS T
-- Tạo truy vấn động
PRINT(@_Columns5)
SET @_Str5 = '
SELECT ProductId, ' + @_Columns5 + '
FROM #Tmp
GROUP BY ProductId
ORDER BY ProductId'
-- Thực thi truy vấn động
EXEC sp_executesql @_Str5

--Cách 2: Sử dụng truy vấn theo SL và Tiền
DECLARE @_cols NVARCHAR(MAX), @_Query NVARCHAR(MAX), @_colinTien NVARCHAR(MAX), @_colinSL NVARCHAR(MAX) 
SELECT @_cols = STRING_AGG('ISNULL(SUM(SL_' + CustomerCode + '), '''') AS SL_' + CustomerCode +',
		ISNULL(SUM(Tien_' + CustomerCode + '), '''') AS Tien_' + CustomerCode, ',')
		FROM (SELECT DISTINCT CustomerCode FROM #Tmp) AS T
PRINT(@_cols)
SELECT @_colinSL = STRING_AGG('[SL_' + CustomerCode + ']' , ', ')
	FROM (SELECT DISTINCT CustomerCode FROM #Tmp) AS T
SELECT @_colinTien = STRING_AGG('[Tien_' + CustomerCode + ']' , ', ')
	FROM (SELECT DISTINCT CustomerCode FROM #Tmp) AS T
SET @_Query = 'SELECT ProductId, ' + @_cols + ' 
				FROM (SELECT ProductId, Quantity, Amount, ''SL_'' + CustomerCode AS SL, ''Tien_'' + CustomerCode AS Tien
				FROM #Tmp) AS Tmp
				PIVOT(SUM(Quantity) FOR SL IN ('+@_colinSL+')) AS Pv
				PIVOT(SUM(Amount) FOR Tien IN ('+@_colinTien+')) AS Pv1
				GROUP BY ProductId
				'
EXEC sp_executesql @_Query;
--PRINT (@_Query)

--Cách 3: Chữa bài của anh Quyền ver1
DECLARE @_StrAll NVARCHAR(1000) = '', @_StrSL NVARCHAR(1000) = '',  @_StrTien NVARCHAR(1000) = '', @_StrExecC4V1 NVARCHAR(1000)
IF OBJECT_ID ('Tempdb..#bai5') IS NOT NULL DROP TABLE #bai5
SELECT ProductId, 'SL_' + CustomerCode AS SL_Customer, 'Tien_' + CustomerCode AS Tien_Customer, SUM(Quantity) AS Quantity, SUM(Amount) AS Amount
INTO #bai5
FROM #Tmp
GROUP BY ProductId, CustomerCode
--Xử lý chuỗi để hiển thị kết quả
SELECT @_StrAll = @_StrAll + ',ISNULL(SUM(' + SL_Customer + '), 0) AS ' + SL_Customer + ',ISNULL(SUM(' + Tien_Customer + '), 0) AS ' + Tien_Customer
FROM #bai5
GROUP BY SL_Customer, Tien_Customer

SET @_StrAll = STUFF(@_StrAll,1,1,'')
--Xử lý chuỗi để PIVOT số lượng
SELECT @_StrSL = @_StrSL + ', ' + SL_Customer
FROM #bai5
GROUP BY SL_Customer

SET @_StrSL = STUFF(@_StrSL,1,1,'')
--Xử lý chuỗi để PIVOT tiền
SELECT @_StrTien = @_StrTien + ', ' + Tien_Customer
FROM #bai5
GROUP BY Tien_Customer

SET @_StrTien = STUFF(@_StrTien,1,1,'')

SET @_StrExecC4V1 = 'SELECT ProductId,' + @_StrAll + '
				FROM #bai5
				PIVOT
				(
				SUM(Quantity) FOR SL_Customer IN ('+@_StrSL+') 
				) AS PVT1
				PIVOT
				(
				SUM(Amount) FOR Tien_Customer IN ('+@_StrTien+') 
				) AS PVT2
				GROUP BY ProductId'
EXECUTE(@_StrExecC4V1)

--Cách 4: Chữa bài của anh Quyền ver2
DECLARE @_StrExecC4V2 NVARCHAR(MAX), @_Columns NVARCHAR(MAX), @_Selects NVARCHAR(MAX) = ''

SET @_Columns = ''
SELECT @_Columns = @_Columns + ', SL_' + CustomerCode + ', Tien_' + CustomerCode
FROM #Tmp
GROUP BY CustomerCode
SET @_Columns = STUFF(@_Columns, 1, 2, '')

SELECT @_Selects = @_Selects + ', ISNULL(SL_' + CustomerCode + ','''') AS SL_' + CustomerCode + ', ISNULL(Tien_' + CustomerCode + ','''') AS Tien_' + CustomerCode
FROM #Tmp
GROUP BY CustomerCode
SET @_Selects = STUFF(@_Selects, 1, 2, '')

SET @_StrExecC4V2 = 'SELECT ProductId, ' + @_Selects + '
					FROM (SELECT ProductId, ''SL_'' + CustomerCode AS SL, Quantity
							FROM #Tmp
							UNION ALL
							SELECT ProductId, ''Tien_'' + CustomerCode AS Tien, Amount
							FROM #Tmp) AS Tmp
					PIVOT
					(
					SUM(Quantity) FOR SL IN ('+ @_Columns +')) AS pvt'
PRINT(@_StrExecC4V2)
EXEC(@_StrExecC4V2)





---------------------------------Bài tập RANKING()-----------------------------------
--Bài 1: Cho biến @_Loai_Baocao. Nếu loại báo cáo = 1 thì các dòng in đậm sẽ nhóm theo vật tư, 
--nếu loại báo cáo = 2 thì các dòng in đậm nhóm theo mã đối tượng
---------------Cách 1: tự làm
USE SvThucTap
DECLARE @_Loai_Baocao INT 
SET @_Loai_Baocao = 1

-- Truy vấn chính: Lấy thông tin chứng từ
SELECT Ct.SoCt, Ct.NgayCt,
    CASE WHEN @_Loai_Baocao = 1 THEN DmVt.MaVt ELSE DmDt.MaDt END AS Ma,
    Ct.DienGiai AS Dien_giai, SUM(CtCt.Tien) AS Tien
FROM Ct	LEFT JOIN CtCt ON Ct.SoCt = CtCt.SoCt
	LEFT JOIN DmVt ON CtCt.MaVt = DmVt.MaVt
	LEFT JOIN DmDt ON Ct.MaDt = DmDt.MaDt
GROUP BY Ct.SoCt, Ct.NgayCt, Ct.DienGiai, 
         CASE WHEN @_Loai_Baocao = 1 THEN DmVt.MaVt ELSE DmDt.MaDt END
UNION ALL
-- Dòng tổng hợp theo Mã vật tư hoặc Mã đối tượng
SELECT NULL AS SoCt, NULL AS NgayCt, 
    CASE WHEN @_Loai_Baocao = 1 THEN DmVt.MaVt ELSE DmDt.MaDt END AS Ma,
    CASE WHEN @_Loai_Baocao = 1 THEN DmVt.TenVt ELSE DmDt.TenDt END AS Dien_giai,
    SUM(CtCt.Tien) AS Tien
FROM Ct	LEFT JOIN CtCt ON Ct.SoCt = CtCt.SoCt
		LEFT JOIN DmVt ON CtCt.MaVt = DmVt.MaVt
		LEFT JOIN DmDt ON Ct.MaDt = DmDt.MaDt
GROUP BY	CASE WHEN @_Loai_Baocao = 1 THEN DmVt.MaVt ELSE DmDt.MaDt END,
			CASE WHEN @_Loai_Baocao = 1 THEN DmVt.TenVt ELSE DmDt.TenDt END
UNION ALL
-- Dòng tổng cộng tất cả các dòng
SELECT NULL AS SoCt, NULL AS NgayCt, NULL AS Ma, N'Tổng cộng' AS Dien_giai, SUM(CtCt.Tien) AS Tien
FROM Ct	LEFT JOIN CtCt ON Ct.SoCt = CtCt.SoCt
		LEFT JOIN DmVt ON CtCt.MaVt = DmVt.MaVt
		LEFT JOIN DmDt ON Ct.MaDt = DmDt.MaDt
ORDER BY Ma, NgayCt, SoCt;

------------Cách 2: chữa bài của anh Quyền (Sử dụng chuỗi truy vấn động)
DECLARE @_LoaiBaoCao NCHAR(1) = '1', @_StrExcC2V1 NVARCHAR(MAX), @_Ma NVARCHAR(32), @_Ten NVARCHAR(128), @_TenBang NVARCHAR(64)

IF OBJECT_ID ('Tempdb..#report') IS NOT NULL DROP TABLE #report
SELECT T1.NgayCt, T1.SoCt, T1.DienGiai, T2.SoLuong*T2.DonGia AS Tien, 1 AS SX, T2.MaVt, T1.MaDt
INTO #report
FROM Ct AS T1 INNER JOIN CtCt AS T2 ON T1.SoCt = T2.SoCt

IF @_LoaiBaoCao = '0'
BEGIN
	SELECT @_Ma = '[MaDt]', @_Ten = '[TenDt]', @_TenBang = 'DMDT'
END ELSE
BEGIN
	SELECT @_Ma = '[MaVt]', @_Ten = '[TenVt]', @_TenBang = 'DMVT'
END
--lấy dữ liệu
SET @_StrExcC2V1 =	'SELECT ROW_NUMBER() OVER(PARTITION BY ' + @_Ma + ' ORDER BY ' + @_Ma + ', NgayCt, SoCt) AS Stt, T1.NgayCt, T1.SoCt, T1.DienGiai
						, '+@_Ma+' AS Ma, T1.Tien, T1.SX
					FROM #report AS T1
					UNION ALL
					SELECT NULL AS Stt, N'''' AS NgayCt, N'''' AS SoCt, T2.' + @_Ma + '+'': ''+ T4.'+ @_Ten+' AS DienGiai
						, T2.'+@_Ma+' AS Ma, SUM(Tien) AS Tien, 0 AS SX
					FROM #report T2 INNER JOIN ' + @_TenBang + ' AS T4 ON T2.'+@_Ma+' = T4.' + @_Ma + '
					GROUP BY T2.'+ @_Ma + ', T4.'+ @_Ten + '
					UNION ALL
					SELECT NULL AS Stt, N'''' AS NgayCt, N'''' AS SoCt, N'''+N'Tổng cộng'+N''' AS DienGiai, N'''' AS Ma,  SUM(Tien) AS Tien, 2 AS SX
					FROM #report AS T3
					ORDER BY '+ @_Ma + ', SX, NgayCt'
PRINT(@_StrExcC2V1)
EXEC sp_ExecuteSQL @_StrExcC2V1

------------Cách 2: chữa bài của anh Quyền (Sử dụng IF ELSE)
DECLARE @_LoaiBaoCaoV2 NCHAR(1) = '1'

IF OBJECT_ID ('Tempdb..#report') IS NOT NULL DROP TABLE #report
SELECT T1.NgayCt, T1.SoCt, T1.DienGiai, T2.SoLuong*T2.DonGia AS Tien, 1 AS SX, T2.MaVt, T1.MaDt
INTO #report
FROM Ct AS T1 INNER JOIN CtCt AS T2 ON T1.SoCt = T2.SoCt

IF @_LoaiBaoCaoV2 = '0'
BEGIN
	--lấy dữ liệu
	SELECT ROW_NUMBER() OVER(PARTITION BY MaDt ORDER BY MaDt, NgayCt, SoCt) AS Stt, T1.NgayCt, T1.SoCt, T1.DienGiai,
		MaDt AS Ma, T1.Tien, T1.SX--, T1.MaDt
	FROM #report AS T1
	UNION ALL
	SELECT NULL AS Stt, N'' AS NgayCt, N'' AS SoCt, T2.MaDt + ': ' + T4.TenDt AS DienGiai,
	T2.MaDt AS Ma, SUM(Tien) AS Tien, 0 AS SX--, T2.MaDt
	FROM #report T2 INNER JOIN DmDt AS T4 ON T2.MaDt = T4.MaDt
	GROUP BY T2.MaDt, T4.TenDt
	ORDER BY MaDt, SX, NgayCt
END ELSE
BEGIN
	--lấy dữ liệu
	SELECT ROW_NUMBER() OVER(PARTITION BY MaVt ORDER BY MaVt, NgayCt, SoCt) AS Stt, T1.NgayCt, T1.SoCt, T1.DienGiai,
		MaVt AS Ma, T1.Tien, T1.SX--, T1.MaVt
	FROM #report AS T1
	UNION ALL
	SELECT NULL AS Stt, N'' AS NgayCt, N'' AS SoCt, T2.MaVt + ': ' + T4.TenVt AS DienGiai,
	T2.MaVt AS Ma, SUM(Tien) AS Tien, 0 AS SX--, T2.MaDt
	FROM #report T2 INNER JOIN DmVt AS T4 ON T2.MaVt = T4.MaVt
	GROUP BY T2.MaVt, T4.TenVt
	ORDER BY MaVt, SX, NgayCt
END


--Bài 2: Hiển thị dữ liệu
------Cách 1: Tự làm
WITH ChiTiet AS (
    -- Lấy chi tiết nhập xuất theo từng ngày và mã vật tư
    SELECT Ct.NgayCt AS Ngay, DmVt.MaVt, Ct.DienGiai,
        SUM(CASE WHEN Ct.LoaiCt = 0 THEN CtCt.SoLuong ELSE 0 END) AS SL_Nhap,
        SUM(CASE WHEN Ct.LoaiCt = 1 THEN CtCt.SoLuong ELSE 0 END) AS SL_Xuat
    FROM Ct
    INNER JOIN CtCt ON Ct.SoCt = CtCt.SoCt
    INNER JOIN DmVt ON CtCt.MaVt = DmVt.MaVt
    GROUP BY Ct.NgayCt, DmVt.MaVt, Ct.DienGiai
),
TonDauFull AS (
    -- Lấy tồn đầu từ bảng TonDau, nếu không có thì mặc định là 0
    SELECT 
        d.MaVt,
        COALESCE(SUM(td.SoLuong), 0) AS TonDau
    FROM DmVt d
    LEFT JOIN TonDau td ON d.MaVt = td.MaVt
    GROUP BY d.MaVt
),
TonKho AS (
    -- Tính tồn kho có cộng thêm tồn đầu
    SELECT det.Ngay, det.MaVt, det.DienGiai, det.SL_Nhap, det.SL_Xuat,
        SUM(det.SL_Nhap - det.SL_Xuat) 
            OVER (PARTITION BY det.MaVt ORDER BY det.Ngay 
                  ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) 
        + COALESCE(td.TonDau, 0) AS Ton
    FROM ChiTiet det
    LEFT JOIN TonDauFull td ON det.MaVt = td.MaVt
),
TonCuoi AS (
    -- Lấy tồn cuối cùng cho từng mã vật tư
    SELECT (
			SELECT MAX(Ngay) + 1 
			FROM TonKho 
			WHERE MaVt = det.MaVt) AS Ngay, 
        det.MaVt, 
        N'Tồn cuối' AS DienGiai, 
        NULL AS SL_Nhap, 
        NULL AS SL_Xuat, 
        MAX(Ton) AS Ton
    FROM TonKho det
    GROUP BY det.MaVt
),
TonDauRow AS (
    -- Tạo dòng Tồn đầu để hiển thị trên báo cáo
    SELECT (
			SELECT MIN(Ngay) - 1 
			FROM TonKho 
			WHERE MaVt = td.MaVt) AS Ngay, 
        td.MaVt, 
        N'Tồn đầu' AS DienGiai, 
        NULL AS SL_Nhap, 
        NULL AS SL_Xuat, 
        td.TonDau AS Ton
    FROM TonDauFull td
)
SELECT * FROM TonDauRow 
UNION ALL
SELECT * FROM TonKho 
UNION ALL
SELECT * FROM TonCuoi 
ORDER BY MaVt, Ngay;

--------Cách 2: Chữa bài của anh Quyền
IF OBJECT_ID ('Tempdb..#NhapXuatTon') IS NOT NULL DROP TABLE #NhapXuatTon
SELECT NULL AS NgayCt, T2.MaVt, N'Tồn đầu' AS DienGiai, 0 AS SL_Nhap, 0 AS SL_Xuat,
	SUM(ISNULL(T1.SoLuong, 0)) AS TonDau, 0 AS SX
INTO #NhapXuatTon
FROM TonDau T1 RIGHT OUTER JOIN DmVt T2 ON T1.MaVt = T2.MaVt
GROUP BY T2.MaVt
UNION ALL
SELECT T1.NgayCt AS NgayCt, T2.MaVt, T1.DienGiai, 
	CASE WHEN T1.LoaiCt = 0 THEN T2.SoLuong ELSE 0 END AS SL_Nhap,
	CASE WHEN T1.LoaiCt = 1 THEN T2.SoLuong ELSE 0 END AS SL_Xuat,
	CAST(0 AS NUMERIC(15,3)) AS TonDau, 1 AS SX
FROM CtCt T2 INNER JOIN Ct T1 ON T2.SoCt = T1.SoCt

IF OBJECT_ID ('Tempdb..#Report') IS NOT NULL DROP TABLE #Report
SELECT *
INTO #Report
FROM #NhapXuatTon
UNION ALL
SELECT NULL AS NgayCt, MaVt, N'Tồn cuối' AS DienGiai, 0 AS SL_Nhap, 0 AS SL_Xuat, 0 AS TonCuoi, 2 AS SX
FROM DmVt
ORDER BY MaVt, SX
--SELECT * FROM #Report

SELECT NgayCt, MaVt, DienGiai, SL_Nhap, SL_Xuat, SUM(TonDau + SL_Nhap - SL_Xuat) OVER(PARTITION BY MaVt ORDER BY SX, NgayCt) AS TonCuoi
FROM #Report
ORDER BY MaVt, SX, NgayCt
--Bài 3: Hiển thị dữ liệu
---------Cách 1: tự làm
WITH Inventory AS (
    -- Lấy tổng tồn đầu kỳ theo mã vật tư
    SELECT NULL AS NgayCt, NULL AS SoCt, t.MaVt, N'Đầu kỳ' AS DienGiai, SUM(t.SoLuong) AS SL_Nhap, SUM(t.Tien) AS Tien_Nhap,
        NULL AS SL_Xuat, NULL AS Tien_Ban, NULL AS TienVon
    FROM TonDau t
    GROUP BY t.MaVt
    UNION ALL
    -- Lấy dữ liệu nhập hàng
    SELECT ct.NgayCt, ct.SoCt, ctct.MaVt, N'Mua hàng' AS DienGiai, ctct.SoLuong AS SL_Nhap, ctct.Tien AS Tien_Nhap,
        NULL AS SL_Xuat, NULL AS Tien_Ban, NULL AS TienVon
    FROM CTCT ctct
    INNER JOIN CT ct ON ctct.SoCt = ct.SoCt
    WHERE ct.LoaiCt = 0  -- Loại 0: Nhập hàng
    UNION ALL
    -- Lấy dữ liệu xuất hàng
    SELECT ct.NgayCt, ct.SoCt, ctct.MaVt, N'Bán hàng' AS DienGiai, NULL AS SL_Nhap, NULL AS Tien_Nhap, ctct.SoLuong AS SL_Xuat, ctct.Tien AS Tien_Ban,
        -- Tính tiền vốn xuất kho dựa trên giá trung bình
        (ctct.SoLuong * (SELECT AVG(TonDau.Tien / NULLIF(TonDau.SoLuong, 0)) 
                        FROM TonDau WHERE TonDau.MaVt = ctct.MaVt)) AS TienVon
    FROM CTCT ctct
    INNER JOIN CT ct ON ctct.SoCt = ct.SoCt
    WHERE ct.LoaiCt = 1  -- Loại 1: Xuất hàng
),
Summary AS (
    -- Tính tổng cộng vật tư (Tổng nhập, tổng xuất, tổng tiền bán, tổng tiền vốn)
    SELECT NULL AS NgayCt, NULL AS SoCt, MaVt, N'Tổng cộng vật tư ' + MaVt AS DienGiai,
        SUM(SL_Nhap) AS SL_Nhap, SUM(Tien_Nhap) AS Tien_Nhap, SUM(SL_Xuat) AS SL_Xuat, SUM(Tien_Ban) AS Tien_Ban, SUM(TienVon) AS TienVon
    FROM Inventory
    GROUP BY MaVt
    UNION ALL
    -- Tính lợi nhuận (Tiền bán - Tiền vốn) cho từng mã vật tư
    SELECT NULL AS NgayCt,  NULL AS SoCt, MaVt, N'Lợi nhuận (Tiền bán - Tiền vốn)' AS DienGiai,
        NULL AS SL_Nhap, SUM(Tien_Ban) - SUM(TienVon) AS Tien_Nhap, NULL AS SL_Xuat, NULL AS Tien_Ban, NULL AS TienVon
    FROM Inventory
    GROUP BY MaVt
)
-- Hiển thị dữ liệu theo thứ tự mã vật tư và ngày chứng từ
SELECT * FROM Inventory
UNION ALL
SELECT * FROM Summary
ORDER BY MaVt, NgayCt;


----------Cách 2: chữa bài của anh Quyền
IF OBJECT_ID('tempdb..#NhapTon') IS NOT NULL DROP TABLE #NhapTon
SELECT NULL AS NgayCt, N'' AS SoCt, DmVt.MaVt, N'Đầu kỳ' AS DienGiai, 
	SUM(ISNULL(TonDau.SoLuong, 0)) AS SL_Nhap, SUM(ISNULL(TonDau.Tien, 0)) AS Tien_Nhap,
	0 AS SL_Xuat, 0 AS Tien_Xuat, 0 AS SX, CAST(0 AS NUMERIC(18,2)) AS TienVon
INTO #NhapTon
FROM DmVt LEFT JOIN TonDau ON DmVt.MaVt = TonDau.MaVt
GROUP BY DmVt.MaVt
UNION ALL
SELECT T1.NgayCt, T1.SoCt, T2.MaVt, T1.DienGiai,
	CASE WHEN T1.LoaiCt = 0 THEN T2.SoLuong ELSE 0 END AS SL_Nhap,
	CASE WHEN T1.LoaiCt = 0 THEN T2.Tien ELSE 0 END AS Tien_Nhap,
	CASE WHEN T1.LoaiCt = 1 THEN T2.SoLuong ELSE 0 END AS SL_Xuat,
	CASE WHEN T1.LoaiCt = 1 THEN T2.Tien ELSE 0 END AS Tien_Xuat,
	1 AS SX, CAST(0 AS NUMERIC(18,2)) AS TienVon
FROM Ct AS T1 INNER JOIN CtCt AS T2 ON T1.SoCt = T2.SoCt

DROP TABLE IF EXISTS #GiaTrungBinh
SELECT MaVt, CASE WHEN SUM(SL_Nhap) <> 0 THEN SUM(Tien_Nhap) / SUM(SL_Nhap) ELSE 0 END AS GiaVon
INTO #GiaTrungBinh
FROM #NhapTon
GROUP BY MaVt

UPDATE #NhapTon SET TienVon = GiaVon * SL_Xuat
FROM #NhapTon Tmp INNER JOIN #GiaTrungBinh Gia ON Gia.MaVt = Tmp.MaVt

SELECT NgayCt,SoCt, MaVt, DienGiai, SL_Nhap, Tien_Nhap, SL_Xuat, Tien_Xuat, TienVon, SX
FROM #NhapTon
UNION ALL
SELECT '' AS NgayCt, '' AS SoCt, MaVt, N'Tổng cộng vật tư' AS DienGiai,
	SUM(SL_Nhap) AS SL_Nhap, SUM(Tien_Nhap) AS Tien_Nhap, SUM(SL_Xuat) AS SL_Xuat, SUM(Tien_Xuat) AS Tien_Xuat,
	SUM(TienVon) AS TienVon, '2' AS SX
FROM #NhapTon
GROUP BY MaVt
UNION ALL
SELECT '' AS NgayCt, '' AS SoCt, MaVt, N'Lợi nhuận' AS DienGiai,
       0 AS SL_Nhap, SUM(Tien_Xuat - TienVon) AS Tien_Nhap, 0 AS SL_Xuat, 0 AS Tien_Xuat,
       0 AS TienVon, '3' AS SX
FROM #NhapTon
GROUP BY MaVt
ORDER BY MaVt, SX