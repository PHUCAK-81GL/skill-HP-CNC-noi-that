---
name: skill-HP-CNC-noi-that
description: Dựng nhanh tủ kệ gỗ công nghiệp dạng hộp (tủ áo, bếp dưới, bếp trên, tủ kho, tủ giày, kệ tivi, hộc kéo) trong SketchUp 2023 để cắt CNC, từ một file SPEC JSON ngắn hoặc từ 25 mẫu có sẵn trong thư viện - plugin HP Noi That CNC tự sinh mộng âm dương dogbone, rãnh hậu, bản lề, chốt đợt, ray hộc, dán cạnh; tự kiểm chồng tấm và va chạm mở cánh; xếp ván, xuất DXF, Excel bảng cắt, PDF sơ đồ cắt. Dùng khi anh Phúc hoặc học viên gọi /skill-HP-CNC-noi-that, hoặc nói "dựng tủ để cắt CNC", "làm tủ áo / tủ bếp CNC", "nesting", "xếp ván", "xuất DXF cắt ván", "bảng cắt ván", "thư viện mẫu nội thất", "SPEC tủ", kể cả khi không nhắc tên skill.
---
# HP Nội thất CNC
`K` = thư mục chứa file SKILL.md này, `T = K/cong-cu`. Không viết Ruby dựng hình mới nếu SPEC diễn tả được.

## Lần đầu trên máy
1. Cần: SketchUp Pro 2023, Python 3 kèm `openpyxl`, `matplotlib`, và plugin kết nối **HP SketchUp MCP** (cổng 9876).
2. `python K/cai.py` (chỉ xem trước) → hỏi người dùng → `python K/cai.py --cai` → khởi động lại SketchUp.
3. Kiểm: `python T/su_call.py ping`. Không trả lời: SketchUp phải mở sẵn một file (màn hình Welcome thì cổng chưa chạy).

## Quy trình
1. Hỏi số còn thiếu: phủ bì, cao trần, chân, độ dày + mã ván, loại ray, thiết bị, hướng nhìn trái/phải. Không tự đoán.
2. Chọn mẫu gần nhất ở bảng mục 1 của `K/thu-vien/THU VIEN MAU.md` (chỉ đọc 45 dòng đầu), xem `K/thu-vien/anh/X.png` nếu cần. Chép `K/thu-vien/mau/X.json` sang thư mục dự án rồi sửa số, KHÔNG sửa mẫu gốc. Đọc `_sai_khac` của mẫu. Cú pháp SPEC: `K/tai-lieu/DINH DANG SPEC.md` mục 1.
3. Chạy: `python T/hpnt.py dung SPEC.json --moi` → `python T/hpnt.py kiem` (mọi mục phải 0) → `python T/hpnt.py anh A.png iso` (xem 1 lần) → `python T/hpnt.py xuat THU_MUC --skp "YYMMDD - Ten"` (phải in `KIEM: DAT`).
4. Báo: số tấm, số tờ, cảnh báo, các mục [KT]. Giao .skp, DXF, Excel, PDF.

Mở cả 25 mẫu trong một file SketchUp: `python T/kiem_25_mau.py --skp "THU VIEN MAU.skp"` (mô hình đang mở phải lưu trước).

## Quy tắc
- Tiêu chuẩn + nguồn số: `K/tai-lieu/TIEU CHUAN.md`. Số máy đọc: `T/hp_noi_that_cnc/tieu_chuan.json`, nơi DUY NHẤT để đổi số; đổi xong chạy lại `cai.py --cai`.
- Bếp dưới: `ho_dinh: 30` (đỉnh cánh cách đáy đá 30, chốt 30/11/2026).
- Chiều sâu mộng, rãnh, cốc và ý nghĩa `_Z3`, `_Z1` CHƯA được xưởng xác nhận: nhắc trước khi đưa ra máy, cắt thử một thùng nhỏ. DXF chỉ có hình theo tag, chưa có G-code. DXF `_B` là mặt dưới, đã lật gương qua trục dọc tờ ván.
- Móc tay, len chân ngoài không mộng; hông giáp thùng bên bị khoét mép trước. Hông giáp nẹp, gia giảm hoặc tủ ngoài SPEC: hỏi rồi ghi `giap`: T/P/TP. Góc khoét vẽ vuông, dao tròn để lại góc bo: báo xưởng.
- Đầu đáy bếp lộ ra ngoài: hỏi rồi ghi `dau_lo`.
- Tấm bị kéo, xoay, co giãn bằng tay: `kiem` báo và `xuat` từ chối. Sửa SPEC rồi dựng lại.
- Chưa hỗ trợ: tủ góc, tấm cong, giường, vách ốp, LED, cam chốt, tay nắm vát, đá, thiết bị.
- Xếp ván theo khung chữ nhật: nhiều tấm cong thì tốn ván hơn phần mềm nesting chuyên dụng.
- Tấm mang thuộc tính ABF giống file mẫu nhưng CHƯA thử nesting bằng ABF.
- Sửa code trong `T`: mở mô hình trống, chạy `python kiem_tinh_nang.py --nguon` (phải `DAT HET`), `kiem_25_mau.py`, `dong_goi.py`, rồi `cai.py --cai`.
- `thu-vien/vat-lieu/`: ảnh vân `MÃ VÁN.jpg`, chỉ để trên máy, KHÔNG đăng GitHub. Thiếu ảnh thì plugin tô màu trơn.
