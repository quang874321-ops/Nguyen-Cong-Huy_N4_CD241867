-- =========================================================================
-- FILE 3: HÀM, THỦ TỤC LƯU TRỮ, VIEW VÀ TRIGGER NGHIỆP VỤ
-- Sinh viên thực hiện: Nguyễn Công Huy - Mã SV: CD241867
-- =========================================================================

USE QuanLyNhaHangLau_Huy;
GO

-- 1. HÀM: Tính tổng tiền thanh toán hóa đơn
CREATE OR ALTER FUNCTION fn_TinhTienHoaDon (
    @DoanhThuGop DECIMAL(18, 2),
    @TienGiamGia DECIMAL(18, 2),
    @PhuThu DECIMAL(18, 2),
    @ThueVAT DECIMAL(4, 2)
)
RETURNS DECIMAL(18, 2)
AS
BEGIN
    DECLARE @ThanhTienSauGiam DECIMAL(18, 2);
    SET @ThanhTienSauGiam = @DoanhThuGop - ISNULL(@TienGiamGia, 0) + ISNULL(@PhuThu, 0);
    IF @ThanhTienSauGiam < 0 SET @ThanhTienSauGiam = 0;
    RETURN ROUND(@ThanhTienSauGiam * (1 + ISNULL(@ThueVAT, 0.08)), 0);
END;
GO

-- 2. VIEW: Thống kê bảng công quy đổi (GLV) và thưởng phạt nhân viên
CREATE OR ALTER VIEW vw_BaoCaoBangCong_GLV
AS
SELECT 
    nv.MaNV,
    nv.HoTen,
    nv.BoPhan,
    nv.LoaiHopDong,
    COUNT(pc.MaCa) AS SoCaLamViec,
    SUM(pc.SoGioQuyDoiGLV * clv.HeSoLuong) AS TongGioGLV,
    SUM(clv.PhuCapCa) AS TongTienPhuCap,
    SUM(pc.ThuongKPI) AS TongThuongDoanhThu,
    SUM(pc.TienPhat) AS TongKhauTruPhat
FROM NHAN_VIEN nv
LEFT JOIN PHAN_CONG_CHAM_CONG pc ON nv.MaNV = pc.MaNV AND pc.TrangThai IN (N'Đã duyệt', N'Đã chốt')
LEFT JOIN CA_LAM_VIEC clv ON pc.MaCa = clv.MaCa
GROUP BY nv.MaNV, nv.HoTen, nv.BoPhan, nv.LoaiHopDong;
GO

-- 3. VIEW: Danh sách nguyên liệu sắp hết cần nhập thêm
CREATE OR ALTER VIEW vw_NguyenLieuCanNhap
AS
SELECT 
    MaNL,
    TenNguyenLieu,
    DonViTinh,
    TonKhoHienTai,
    TonToiThieu,
    (TonToiThieu - TonKhoHienTai) AS DinhMucCanNhap
FROM NGUYEN_LIEU
WHERE TonKhoHienTai <= TonToiThieu;
GO

-- 4. THỦ TỤC: Quản lý xác thực mã PIN duyệt hủy món đã chế biến
CREATE OR ALTER PROCEDURE sp_QuanLyDuyetHuyMon
    @MaHD VARCHAR(20),
    @MaMon VARCHAR(15),
    @MaNV_QuanLy VARCHAR(15),
    @MaPIN VARCHAR(10),
    @LyDoHuy NVARCHAR(255),
    @TruKho BIT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (
            SELECT 1 FROM NHAN_VIEN 
            WHERE MaNV = @MaNV_QuanLy AND VaiTro = N'Quản lý' AND MaPIN = @MaPIN
        )
        BEGIN
            RAISERROR(N'Sai mã PIN hoặc tài khoản không có quyền Quản lý!', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        UPDATE CHI_TIET_HOA_DON
        SET TrangThaiCheBien = N'Đã hủy',
            LyDoHuy = @LyDoHuy,
            NguoiDuyetHuy = @MaNV_QuanLy
        WHERE MaHD = @MaHD AND MaMon = @MaMon;

        IF @TruKho = 1
        BEGIN
            UPDATE nl
            SET nl.TonKhoHienTai = nl.TonKhoHienTai - (ct.SoLuong * bom.SoLuongTieuHao)
            FROM NGUYEN_LIEU nl
            INNER JOIN DINH_MUC_BOM bom ON nl.MaNL = bom.MaNL
            INNER JOIN CHI_TIET_HOA_DON ct ON bom.MaMon = ct.MaMon
            WHERE ct.MaHD = @MaHD AND ct.MaMon = @MaMon;
        END

        DECLARE @TongMoi DECIMAL(18, 2);
        SELECT @TongMoi = ISNULL(SUM(SoLuong * DonGia), 0)
        FROM CHI_TIET_HOA_DON
        WHERE MaHD = @MaHD AND TrangThaiCheBien <> N'Đã hủy';

        UPDATE HOA_DON
        SET DoanhThuGop = @TongMoi,
            TongThanhToan = dbo.fn_TinhTienHoaDon(@TongMoi, TienGiamGia, PhuThu, ThueVAT)
        WHERE MaHD = @MaHD;

        INSERT INTO NHAT_KY_HE_THONG (HanhDong, DoiTuongTacDong, LyDo, MaNV)
        VALUES (N'Xác nhận PIN hủy món', @MaHD + ' - ' + @MaMon, @LyDoHuy, @MaNV_QuanLy);

        COMMIT TRANSACTION;
        PRINT N'Đã duyệt hủy món và cập nhật hóa đơn thành công!';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- 5. TRIGGER 1: Tự động trừ kho BOM và giải phóng bàn khi thanh toán
CREATE OR ALTER TRIGGER trg_CapNhatKhoVaBanKhiThanhToan
ON HOA_DON
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(TrangThai)
    BEGIN
        UPDATE nl
        SET nl.TonKhoHienTai = nl.TonKhoHienTai - (ct.SoLuong * bom.SoLuongTieuHao)
        FROM NGUYEN_LIEU nl
        INNER JOIN DINH_MUC_BOM bom ON nl.MaNL = bom.MaNL
        INNER JOIN CHI_TIET_HOA_DON ct ON bom.MaMon = ct.MaMon
        INNER JOIN inserted i ON ct.MaHD = i.MaHD
        INNER JOIN deleted d ON i.MaHD = d.MaHD
        WHERE i.TrangThai = N'Đã thanh toán' 
          AND d.TrangThai <> N'Đã thanh toán'
          AND ct.TrangThaiCheBien <> N'Đã hủy';

        UPDATE b
        SET b.TrangThai = N'Trống'
        FROM BAN b
        INNER JOIN inserted i ON b.MaBan = i.MaBan
        WHERE i.TrangThai = N'Đã thanh toán';
    END
END;
GO

-- 6. TRIGGER 2: Bảo vệ dữ liệu bảng công đã chốt (QT07)
CREATE OR ALTER TRIGGER trg_ChanSuaBangCongDaChot
ON PHAN_CONG_CHAM_CONG
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM deleted WHERE TrangThai = N'Đã chốt')
    BEGIN
        RAISERROR(N'Bảng công kỳ này đã khóa sổ (Đã chốt), không được phép sửa trực tiếp!', 16, 1);
        RETURN;
    END

    UPDATE pc
    SET pc.GioVaoThucTe = i.GioVaoThucTe,
        pc.GioRaThucTe = i.GioRaThucTe,
        pc.SoGioQuyDoiGLV = i.SoGioQuyDoiGLV,
        pc.ThuongKPI = i.ThuongKPI,
        pc.TienPhat = i.TienPhat,
        pc.MinhChungURL = i.MinhChungURL,
        pc.TrangThai = i.TrangThai,
        pc.NguoiDuyet = i.NguoiDuyet
    FROM PHAN_CONG_CHAM_CONG pc
    INNER JOIN inserted i ON pc.MaNV = i.MaNV AND pc.MaCa = i.MaCa AND pc.NgayLamViec = i.NgayLamViec;
END;
GO
