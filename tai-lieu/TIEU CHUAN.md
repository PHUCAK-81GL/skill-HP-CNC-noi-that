# Quy trình dựng hình và tiêu chuẩn kỹ thuật nội thất gỗ CN – CNC
Rút từ 7 file sản xuất (27/12/2026), tên công trình mã hóa CT-A đến CT-G.
**[ĐO]** = đo trực tiếp trong file · **[ĐX]** = suy ra/đề xuất · **[KT]** = cần kiểm tra trước khi sản xuất. Số máy đọc: `cong-cu/hp_noi_that_cnc/tieu_chuan.json`.

## 1. Quy trình trong 7 file
1. Dựng từng tấm là 1 group 3D đúng kích thước **hoàn thiện**, đặt đúng vị trí lắp.
2. Đặt tên `TỦ_Tn_VAI TRÒ` (Tn = thùng số n): HÔNG T/P, ĐÁY, NÓC, XẮN (vách đứng), ĐỢT, HẬU, LEN CHÂN, ĐỠ ĐÁY, CHỈ NÓC, BẠ (giằng bếp), MÓC TAY, GIA GIẢM (bù tường), CÁNH, MẶT HỘC, HỘC/THÙNG HK.
3. Gán vật liệu theo mã ván. Cánh gắn tag riêng để ẩn/hiện.
4. Ghép mộng âm dương → rãnh hậu → rãnh đáy hộc → bản lề → chốt đợt → LED → dán cạnh.
5. Đánh số, dán nhãn (`__54. TỦ ÁO 1_T1_HÔNG T`), chọn mặt dán nhãn.
6. Nesting lên khổ 1220×2440 theo từng mã + độ dày → đánh thứ tự cắt chống bay (TRAI/PHAI/TREN n) → xuất máy.

## 2. Vật liệu, nesting
| Hạng mục | Số | Nguồn |
|---|---|---|
| Ván thân | 17 (CT-D) · 17,5 (CT-E, CT-F, CT-C) · 18 (CT-A, CT-B, CT-G) | [ĐO] |
| Hậu | 9,5 (CT-D dùng hậu 17) | [ĐO] |
| Khe giữa các tấm / lề ván | 7 (CT-F 6) / 3 | [ĐO] |
| Trừ chỉ | 1,0 mm mỗi cạnh dán: cắt = hoàn thiện − 1 | [ĐO] so tấm 3D với đường cắt |

## 3. Ghép thùng
| Chi tiết | Quy tắc | Nguồn |
|---|---|---|
| Mộng dương | dài 13; canh ≥300: rộng 50 cách mép 50 · 180–300: 40 cách 30 · 100–180: 30 cách 30 | [ĐO] |
| Mộng âm | rộng = mộng + 2 (thông thủy), hai đầu khoét R2,5 (dogbone, phủ bì +7); dày = ván + 0,2 | [ĐO] 1.529/1.667 hốc |
| Sâu mộng âm | 14 (= 13 + 1) | [KT] không có trong file .skp |
| Lỗ khoan mồi | Ø4, cách mép mộng 10 về phía mép tấm | [ĐO] |
| Hai mộng đối nhau trên 1 vách | so le 60 | [ĐX] 13+13 > 17,5 |
| Rãnh hậu | rộng 10, sâu 11, mép trong cách lưng hông 17,25, chạy quá đầu 3; hậu ăn vào hông 10 | [ĐO]; sâu 11 theo tên "RANH HAU_Z11" [KT] |
| Đáy, nóc, xắn, đợt | sâu = hông − 27 | [ĐO] |
| Hậu rộng quá khổ | nối tại tim xắn | [ĐO] |
| Chốt đợt di động | Ø5, cách mỗi mép đợt 50, đỉnh lỗ = mặt dưới đợt | [ĐO] |

## 4. Tủ áo, bếp
- Tủ áo: hông xuống đất, chân 80–100; thùng trên kê khung "đỡ đáy" cao 30, nóc hạ 17,5 và có chỉ nóc rộng 50. [ĐO]
- Móc tay, len chân ngoài: KHÔNG mộng. Hông giáp thùng khác hoặc nẹp/gia giảm: khoét vuông mép trước (cao bằng thanh × sâu bằng dày ván), thanh chạy ra hết mặt ngoài hông; đáy chỗ khoét không dán chỉ. Hông lộ ngoài cùng và xắn cuối: thanh tì vào mặt trong. Hai khoang liền nhau cùng cao độ: 1 thanh qua xắn. Thùng kề nhau: len chân 1 thanh liền. Đính chính 27/12/2026: bản trước ghi nhầm là khoét ở hông lộ. [ĐO: 24 thanh móc tay ở 4 file; thùng hộc giấu cánh ở 5 file] Plugin đã làm theo.
- Thùng hộc giấu cánh: thanh móc tay chạy liền qua mọi vách, vách khoét mép trước. Riêng TỦ ÁO 2_T3 (CT-E) thanh dừng ở vách phải và mô hình chưa khoét vách. [ĐO]
- Bếp dưới: cao 870 chưa kể đá, sâu 600, chân 100; đáy phủ hết, hông cắm mộng xuống đáy; nóc là 2 bạ cao 70. Đỉnh cánh hạ 21,5 so với đỉnh thùng. [ĐO]
  → Tiêu chuẩn chốt 30/11/2026 (đỉnh cánh cách đáy đá 30) được **ưu tiên**: ghi `ho_dinh: 30`.
- Bếp trên: sâu 380, cao 900, đáy cách sàn khoảng 1.528. [ĐO]
- Thùng hộc giấu sau cánh: lùi 70, thụt mỗi bên 45–50 tránh bản lề. [ĐO]

## 5. Cánh, bản lề
| Hạng mục | Số | Nguồn |
|---|---|---|
| Khe giữa 2 cánh | 2 (bếp, CT-D: 3); mép ngoài = nửa khe | [ĐO] |
| Cốc | Ø35, tâm cách mép cánh 22, cách đầu 100 hoặc 80, chia đều | [ĐO] |
| Loại | A thẳng: cánh phủ hông 15–17 · B cong ít: phủ 7–8 · C cong nhiều: lọt lòng, hở 1–2 | [ĐO] |
| Số cái | cao ≤1.000: 2 · ≤1.400: 3 · ≤2.050: 4 · ≤2.500: 5 | [ĐO] trong khoảng 324–1.005 / 945–1.250 / 1.480–2.018 / 2.098–2.400; ngưỡng ở giữa là [ĐX] |
| Sâu cốc | 13 | [KT] theo hãng |

## 6. Hộc kéo
| | Ray bi | Ray âm |
|---|---|---|
| Hở mỗi bên | 13,5 | 6 |
| Đáy nâng | 10 | 13 |
| Phay hạ thành trong | – | băng 13 dưới đáy, tag `ABF_BAO HK_Z3` [KT: sâu 3 hay chừa lại 3] |

Đáy 9,5 ăn vào hồi mỗi bên 10, rãnh 9,8. Thanh trước/sau đứng trên đáy, mộng 13 vào hồi. Đáy hộp cao hơn mép dưới mặt hộc 26,5. [ĐO]
Khe hở ray: chốt theo ray thực mua. [KT]

## 7. Dán cạnh
Cánh, mặt hộc: 4 cạnh · hông, đáy, nóc, xắn, đợt: cạnh trước · hồi hộc: trên + dưới · thanh trước/sau hộc: trên · len chân, bạ: dưới · hậu, khung chân: không. [ĐO: trường hợp phổ biến nhất]. Đáy phủ hết của tủ bếp dưới: thường dán trước + sau, đầu trái/phải chỉ dán khi lộ (`dau_lo`) [ĐO]. Cạnh có mộng không dán. Cánh vát tay: "VÁT 45".

## 8. LED, cong
LED 4×8: rãnh 4,2 (`ABF_LED 4X8`), dừng cách đầu 10; LED nhôm: rãnh 17 (`ABF_RANH_LED`). Uốn cong: `ABF_RANH_UONCONG` + `ABF_RANH_BAOVE`, chạy quá mép 2,5–3; `ABF_Z1` là vùng phay mỏng. [ĐO phần hình; chiều sâu KT]

## 9. Điểm cần xưởng chốt
1. Chiều sâu thật trên máy: mộng âm 14, rãnh hậu 11, cốc 13, chốt đợt 12.
2. Ý nghĩa `_Z3`, `_Z1`: phay sâu hay chừa lại?
3. Khe ray theo hãng ray đang dùng.
4. Máy CNC và post đang chạy. Công cụ mới ra DXF theo tag, **chưa** ra G-code.
