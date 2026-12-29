# skill-HP-CNC-noi-that
Skill Claude Code dựng tủ kệ gỗ công nghiệp trong SketchUp để cắt CNC, kèm thư viện 25 mẫu. Tác giả: Nguyễn Hữu Phúc.

Từ một file SPEC ngắn, công cụ dựng từng tấm ván, sinh mộng, rãnh hậu, lỗ bản lề, chốt đợt, ray hộc, dán cạnh, kiểm chồng tấm và va cánh, rồi xếp ván và xuất DXF, Excel bảng cắt, PDF sơ đồ cắt.

| Thư mục | Nội dung |
|---|---|
| `SKILL.md` | Hướng dẫn cho Claude |
| `cong-cu/` | Plugin SketchUp (`HP_NoiThatCNC.rbz` và mã nguồn), lệnh điều khiển, xếp ván, bộ kiểm |
| `thu-vien/` | 25 mẫu SPEC, ảnh từng mẫu, bảng kích thước hay gặp |
| `tai-lieu/` | Tiêu chuẩn dựng hình, cú pháp SPEC |

## Cài
1. Cần SketchUp Pro 2023, Python 3 (`pip install openpyxl matplotlib`) và plugin kết nối HP SketchUp MCP.
2. Đặt thư mục này vào `%USERPROFILE%\.claude\skills\skill-HP-CNC-noi-that`.
3. Chạy `python cai.py` để xem trước, `python cai.py --cai` để cài plugin, rồi khởi động lại SketchUp.
4. Mở phiên Claude mới, gọi `/skill-HP-CNC-noi-that`.

## Giới hạn
- Chưa thử cắt trên máy CNC thật. Chiều sâu phay, khe ray, tâm bản lề phải được xưởng xác nhận; nên cắt thử một thùng nhỏ trước.
- Chưa có G-code. Chưa hỗ trợ tủ góc, tấm cong, giường, vách ốp, đèn LED.
- Mẫu là số đo từ công trình đã làm, không phải tiêu chuẩn. Đọc mục `_sai_khac` trong từng mẫu.
