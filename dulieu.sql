
USE QuanLyNhaHangLau_Huy;
GO

-- 1. Khu vực & Bàn
INSERT INTO KHU_VUC VALUES 
('KV_T1', N'Tầng 1 - Khu vực Sảnh', 0),
('KV_T2', N'Tầng 2 - Ban công thoáng', 0),
('KV_VIP', N'Phòng VIP Gia đình', 250000);

INSERT INTO BAN VALUES 
('BAN01', N'Bàn Số 01', 4, N'Đang phục vụ', 'KV_T1'),
('BAN02', N'Bàn Số 02', 6, N'Trống', 'KV_T1'),
('BAN03', N'Bàn Số 03', 4, N'Đã đặt trước', 'KV_T2'),
('VIP02', N'Phòng VIP 02', 12, N'Trống', 'KV_VIP');

-- 2. Đặt bàn
INSERT INTO DAT_BAN VALUES 
('BOOK001', N'Phạm Hoàng Nam', '0987654321', 4, '2026-12-13 19:30:00', N'Chờ nhận bàn', 'BAN03');

-- 3. Nhân viên 
INSERT INTO NHAN_VIEN VALUES 
('NV_HUY', N'Nguyễn Công Huy', N'Quản lý', N'Điều hành', N'Chính thức', 'huync_ql', 'Huy@12345', '8888'),
('NV_SON', N'Vũ Danh Sơn', N'Thu ngân', N'Thu ngân', N'Chính thức', 'sonvd_tn', 'Son@12345', '2222'),
('NV_NGHIA', N'Cao Văn Nghĩa', N'Phục vụ', N'Sảnh', N'Part-time', 'nghiacv_pv', 'Nghia@123', NULL),
('NV_QUANG', N'Dương Việt Quang', N'Bếp', N'Bếp', N'Chính thức', 'quangdv_bep', 'Quang@123', NULL),
('NV_LAN', N'Trần Thị Ngọc Lan', N'Thủ kho', N'Kho', N'Chính thức', 'lantn_kho', 'Lan@12345', NULL);

-- 4. Ca làm việc
INSERT INTO CA_LAM_VIEC VALUES 
('CA01', N'Ca Sáng Tiêu Chuẩn', '08:30:00', '16:30:00', 1.0, 0),
('CA02', N'Ca Tối Tiêu Chuẩn', '15:30:00', '23:30:00', 1.0, 35000),
('CA03', N'Ca Gãy Trưa & Tối', '10:00:00', '21:30:00', 1.0, 60000),
('CA04', N'Ca Tăng Cường Đêm', '22:00:00', '01:30:00', 1.5, 45000);

-- 5. Phân công & Chấm công
INSERT INTO PHAN_CONG_CHAM_CONG VALUES 
('NV_NGHIA', 'CA02', '2026-12-13', '2026-12-13 15:30:00', '2026-12-13 23:30:00', 8.0, 60000, 0, 'minhchung/ca_toi_nghia.png', N'Đã duyệt', 'NV_HUY'),
('NV_QUANG', 'CA02', '2026-12-13', '2026-12-13 15:25:00', '2026-12-13 23:35:00', 8.0, 60000, 0, NULL, N'Đã duyệt', 'NV_HUY');

-- 6. Danh mục & Món ăn
INSERT INTO DANH_MUC VALUES 
('CAT01', N'Nước lẩu đặc trưng'),
('CAT02', N'Thịt bò & Hải sản'),
('CAT03', N'Set Combo Lẩu'),
('CAT04', N'Nước giải khát');

INSERT INTO MON_AN VALUES 
('MON01', N'Nước lẩu cay tê', N'Nồi', 109000, N'Cả ngày', N'Còn', 'CAT01'),
('MON02', N'Gầu bò Úc thái lát (200g)', N'Đĩa', 139000, N'Cả ngày', N'Còn', 'CAT02'),
('MON03', N'Combo Lẩu Hải Sản 4 người', N'Set', 649000, N'Tối', N'Còn', 'CAT03'),
('MON04', N'Trà đào cam sả', N'Ly', 35000, N'Cả ngày', N'Còn', 'CAT04');

-- 7. Nguyên liệu & Định mức BOM
INSERT INTO NGUYEN_LIEU VALUES 
('NL_COT', N'Cốt lẩu cô đặc', N'Lít', 45.0, 8.0),
('NL_BO', N'Thịt gầu bò Úc nhập khẩu', N'Kg', 35.0, 5.0),
('NL_TRA', N'Cốt trà đào đóng chai', N'Lít', 30.0, 5.0);

INSERT INTO DINH_MUC_BOM VALUES 
('MON01', 'NL_COT', 1.500),
('MON02', 'NL_BO', 0.200),
('MON03', 'NL_COT', 1.500),
('MON03', 'NL_BO', 0.500),
('MON04', 'NL_TRA', 0.250);

-- 8. Khuyến mãi
INSERT INTO KHUYEN_MAI VALUES 
('SALE15', N'Ưu đãi giảm 15% cuối tuần', N'Phần trăm', 15, '2026-12-01', '2026-12-31'),
('VOUCHER100', N'Tặng voucher 100.000đ bàn trên 500k', N'Tiền mặt', 100000, '2026-12-01', '2026-12-31');

-- 9. Hóa đơn & Chi tiết hóa đơn mẫu
INSERT INTO HOA_DON VALUES 
('BILL2026121301', '2026-12-13 18:45:00', NULL, 823000, 100000, 0, 0.08, 780840, N'Chuyển khoản QR', N'Đang phục vụ', 'BAN01', 'NV_NGHIA', 'NV_SON', 'VOUCHER100');

INSERT INTO CHI_TIET_HOA_DON VALUES 
('BILL2026121301', 'MON03', 1, 649000, N'Nước lẩu chia 2 ngăn', N'Hoàn thành', NULL, NULL),
('BILL2026121301', 'MON02', 1, 139000, NULL, N'Hoàn thành', NULL, NULL),
('BILL2026121301', 'MON04', 1, 35000, N'Ít đá', N'Hoàn thành', NULL, NULL);

-- 10. Nhật ký hệ thống
INSERT INTO NHAT_KY_HE_THONG (HanhDong, DoiTuongTacDong, LyDo, MaNV) VALUES 
(N'Phê duyệt lịch trực', N'NV_NGHIA - CA02 (13/12/2026)', N'Xác nhận đủ nhân sự sảnh tối', 'NV_HUY');
GO
