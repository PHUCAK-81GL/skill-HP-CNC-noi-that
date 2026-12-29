# THƯ VIỆN MẪU NỘI THẤT (đo từ 7 file NESTING sản xuất thật)

Lập bằng script ngày 27/12/2026, đơn vị mm. Nhận được **117 thùng** hình hộp, **84 món/cụm** (nhiều thùng ghép, giường, vách...), **25 mẫu** SPEC.
Mọi số dưới đây là SỐ ĐO từ file, không phải tiêu chuẩn. Ít mẫu (dưới 5) thì chỉ nên tham khảo.

- 4 mẫu `tu_ao_2k_hoc_sau_canh_1700`, `tu_ao_3k_6canh_2282`, `tu_ao_2k_4hoc_sau_canh_2120`, `tu_ao_4canh_chan_roi_2064` dùng `thung_hoc` (hộc sau cánh); cột Khoang ghi theo bản gốc, số đúng nằm trong SPEC.
- `mau/*.json`: SPEC tủ, đọc `_sai_khac` trước khi dùng. `anh/*.png`: hình chiếu đứng cùng tên.

## 1. Chọn mẫu

| Mẫu (`mau/…json`) | Loại | R×S×C (SPEC) | Kiểu | Khoang | Nguồn |
|---|---|---|---|---|---|
| tu_ao_2k_3canh_1hoc_1250 | tủ áo | 1250×580×2000 | dung, nóc tam | 807.1[2C][1Đ] + 390.4[1H][1C][1Đ] | CT-E: TỦ ÁO 1_T1 |
| tu_ao_thung_tren_2k_1250 | tủ áo | 1250×580×590 | dung, nóc tam | 807.1[2C] + 390.4[1C] | CT-E: TỦ ÁO 1_T2 |
| tu_ao_2k_hoc_sau_canh_1700 | tủ áo | 1700×580×2100 | dung, nóc tam | 1107.1[2H][2C] + 540.4[1C][2Đ] | CT-E: TỦ ÁO 2_T3 |
| tu_ao_3k_6canh_2282 | tủ áo | 2282.5×580×1900 | dung, nóc tam | 734.6[1H][2C][1Đ] + 743.3[1H][2C] + 734.6[2C] | CT-F: TỦ ÁO_T1 |
| tu_ao_2k_4hoc_sau_canh_2120 | tủ áo | 2119.8×580×2117 | dung, nóc tam | 1034.2[4H][2C][1Đ] + 1034.6[2C][1Đ] | CT-D: TA_T5 |
| tu_ao_thung_tren_4canh_2200 | tủ áo | 2200×580×583 | treo, nóc tam | 1074.6[2C] + 1074.4[2C] | CT-D: TA_T6 |
| tu_ao_ke_hep_368 | tủ áo | 368×400×1977 | treo, nóc tam | 334[1C][3Đ] | CT-D: TA_T2 |
| tu_ao_4canh_chan_roi_2064 | tủ áo | 2064×576×2200 | bep_duoi, nóc tam | 1005[1H][2C][1Đ] + 1005[1H][2C][1Đ] | CT-G: TA1_T3 |
| tu_ao_thung_duoi_hoc_1731 | tủ áo | 1731.5×578.5×670 | bep_duoi, nóc tam | 840.8[1H][2C] + 836.7[1H][2C] | CT-B: TA1_T1 |
| tu_ao_thung_tren_cao_866 | tủ áo | 865.5×578.5×2254 | treo, nóc tam | 829.5[2C][2Đ] | CT-B: TA1_T2 |
| ke_ho_dau_tu_419 | tủ áo | 418.8×570×2450 | bep_duoi, nóc tam | 383.7[4Đ] | CT-C: TA_T2 |
| tu_thap_3canh_1237 | tủ thấp | 1237.5×280×845 | dung, nóc tam | 798.7[2C][1Đ] + 386.2[1C][1Đ] | CT-F: TỦ THẤP_T2 |
| tu_giay_thung_tren_1060 | tủ giày | 1060×580×1277.5 | dung, nóc tam | 1024[2C][2Đ] | CT-B: TỦ GIÀY_T3 |
| tu_kho_2dot_600 | tủ kho | 600×600×1480 | treo, nóc tam | 564[1C][2Đ] | CT-A: TỦ KHO 2 |
| tu_kho_1canh_cao_601 | tủ kho | 601×589.9×2526.5 | bep_duoi, nóc tam | 565[1C][1Đ] | CT-B: TỦ KHO |
| tu_vi_song_600 | tủ vi sóng | 600×600×1530 | bep_duoi, nóc tam | 564[1C][2Đ] | CT-A: TỦ VI SÓNG |
| bep_duoi_2k_1260 | bếp dưới | 1260×600×870 | bep_duoi, nóc ba | 341[1C] + 865[2H] | CT-A: BẾP DƯỚI_T1 |
| bep_duoi_2k_nho_784 | bếp dưới | 784×600×870 | bep_duoi, nóc ba | 365[1C] + 365 | CT-A: BẾP DƯỚI_T5 |
| bep_duoi_2mat_hoc_700 | bếp dưới | 700×600×870 | dung, nóc ba | 664[2H] | CT-A: BẾP DƯỚI_T3 |
| bep_duoi_2canh_965 | bếp dưới | 965×600×870 | dung, nóc ba | 929[2C] | CT-A: BẾP DƯỚI_T4 |
| bep_duoi_1canh_406 | bếp dưới | 406×580×850 | bep_duoi, nóc ba | 370[1C] | CT-B: BẾP DƯỚI_T3 |
| bep_tren_3k_5canh_2052 | bếp trên | 2052×380×900 | treo, nóc tam | 341[1C][1Đ] + 874[2C][1Đ] + 765[2C] | CT-A: BẾP TRÊN_T1 |
| bep_tren_noi_3k_2052 | bếp trên | 2052×380×480 | treo, nóc tam | 341[1C] + 874[2C] + 765[2C] | CT-A: BẾP TRÊN_T2 |
| bep_tren_2k_4canh_1509 | bếp trên | 1509×380×1006.8 | treo, nóc tam | 865[1C][1Đ] + 590[2C][1Đ] | CT-B: BẾP TRÊN_T5 |
| ke_tivi_thap_3hoc_1731 | kệ tivi | 1730.9×485×349.8 | dung, nóc tam | 550.1[1H] + 558.8[1H] + 550[1H] | CT-B: TỦ TIVI_THÙNG THẤP_T1 |

H = hộc, C = cột cánh, Đ = đợt. Kiểm: khoang + xắn + 2 hông = R, đạt 25/25 mẫu (sai ≤ 1 mm; khoang đo từ chính các tấm hông/xắn). Kiểm độc lập bằng bề rộng tấm đáy: khớp 24/25.

**Dùng khi nào**
- Tủ áo 2 tầng thùng: `tu_ao_2k_3canh_1hoc_1250` (dưới) + `tu_ao_thung_tren_2k_1250` (trên). Tủ 3 khoang 6 cánh: `tu_ao_3k_6canh_2282`.
- Hộc giấu sau cánh: `tu_ao_2k_hoc_sau_canh_1700`, `tu_ao_2k_4hoc_sau_canh_2120`, `tu_ao_4canh_chan_roi_2064`.
- Thùng thấp có hộc + thùng cao chồng lên: `tu_ao_thung_duoi_hoc_1731` + `tu_ao_thung_tren_cao_866`. Đầu tủ hẹp: `tu_ao_ke_hep_368` (có cánh), `ke_ho_dau_tu_419` (kệ hở).
- Bếp dưới: thẳng nhiều khoang `bep_duoi_2k_1260`; 2 mặt hộc `bep_duoi_2mat_hoc_700`; 2 cánh rộng `bep_duoi_2canh_965`; khoang hẹp `bep_duoi_1canh_406`.
- Bếp trên: `bep_tren_3k_5canh_2052` + thùng nối trần `bep_tren_noi_3k_2052`; cánh chia tầng `bep_tren_2k_4canh_1509`.

## 2. Dải kích thước

### Tủ áo (thùng đặt dưới = đáy thùng cách sàn ≤ 110; thùng trên = còn lại)
| Thông số | min | trung vị | max | số mẫu | hay gặp nhất |
|---|---|---|---|---|---|
| Sâu thùng (không kể cánh) | 230 | 578 | 600 | 54 | 580 (×17), 578 (×7), 600 (×6) |
| Rộng thùng R | 368 | 1094.6 | 2282.5 | 54 | 1700 (×4), 1112 (×4), 482 (×3) |
| Rộng khoang lọt lòng | 334 | 743.3 | 1666 | 75 | 807 (×6), 735 (×4), 1076 (×4) |
| Cao thùng dưới | 350 | 2074.6 | 2350 | 30 | 2075 (×5), 2100 (×4), 2350 (×4) |
| Cao thùng trên | 450 | 592.8 | 2379 | 24 | 475 (×5), 2254 (×3), 583 (×2) |
| Cao chân (sàn → mặt dưới đáy) | 50 | 100 | 100 | 30 | 100 (×25), 80 (×3), 50 (×2) |
| Rộng cánh | 252.8 | 490 | 564.7 | 94 | 378 (×12), 547 (×10), 558 (×9) |
| Cao cánh | 324 | 1530.5 | 2548 | 94 | 2548 (×8), 1850 (×6), 1990 (×6) |
| Cao mặt hộc lộ | 145 | 197 | 380 | 13 | 197 (×3), 145 (×3), 370 (×2) |
| Cao mặt hộc sau cánh | 174.5 | 240 | 274.5 | 16 | 240 (×8), 223 (×2), 274 (×2) |
| Tổng cao cụm tủ áo | 2445 | 2794.5 | 3079 | 14 | 2945 (×3), 2700 (×2), 2500 (×2) |

### Bếp
| Thông số | min | trung vị | max | số mẫu | hay gặp nhất |
|---|---|---|---|---|---|
| Bếp dưới: sâu thùng | 580 | 590 | 600 | 8 | 600 (×4), 580 (×4) |
| Bếp dưới: sàn → mặt bạ/đỉnh thùng (chưa kể đá) | 850 | 860 | 870 | 8 | 870 (×4), 850 (×4) |
| Bếp dưới: cao chân | 100 | 100 | 100 | 8 | 100 (×8) |
| Bếp dưới: rộng khoang | 315 | 664.2 | 929 | 12 | 664 (×2), 365 (×2) |
| Bếp dưới: cao bạ | 70 | 70 | 80 | 11 | 70 (×8), 80 (×3) |
| Bếp dưới: cao mặt cánh/mặt hộc | 299 | 703 | 747 | 17 | 703 (×7), 747 (×4), 322 (×2) |
| Bếp dưới: hở đỉnh thùng → đỉnh cánh | 21.5 | 33.8 | 46 | 8 | 22 (×4), 46 (×4) |
| Bếp trên (thùng chính): sâu | 380 | 380 | 380.7 | 6 | 380 (×5) |
| Bếp trên (thùng chính): cao | 900 | 1006.8 | 1006.8 | 6 | 1007 (×4) |
| Bếp trên (thùng chính): sàn → đáy thùng | 1520 | 1520 | 1530 | 6 | 1520 (×4) |
| Bếp trên (thùng nối trần): sâu | 380 | 485.1 | 590 | 4 | 590 (×2) |
| Bếp trên (thùng nối trần): cao | 480 | 595.6 | 611.5 | 4 |  |
| Bếp trên: rộng khoang | 341 | 802.2 | 901.5 | 22 | 874 (×5), 341 (×2), 765 (×2) |
| Bếp trên: rộng cánh | 288.2 | 407.5 | 899 | 39 | 443 (×4), 393 (×4), 302 (×4) |

Khoảng hở đỉnh bếp dưới → đáy bếp trên (chưa trừ đá): CT-A: 659 / 660; CT-B: 670.

### Tủ khác
| Thông số | min | trung vị | max | số mẫu | hay gặp nhất |
|---|---|---|---|---|---|
| Tủ kho: rộng thùng | 600 | 600 | 1202 | 5 | 600 (×3) |
| Tủ kho: sâu thùng | 589.9 | 600 | 610.1 | 5 | 600 (×3) |
| Tủ kho: cao thùng | 671.5 | 1430 | 2426.5 | 5 |  |
| Tủ vi sóng: rộng thùng | 600 | 600.5 | 601 | 2 |  |
| Tủ vi sóng: sâu thùng | 600 | 605 | 610 | 2 |  |
| Tủ vi sóng: cao thùng | 1430 | 1928.2 | 2426.5 | 2 |  |
| Tủ lạnh (vỏ): rộng thùng | 886 | 892.8 | 899.5 | 4 | 886 (×2), 900 (×2) |
| Tủ lạnh (vỏ): sâu thùng | 610 | 615 | 620 | 4 | 620 (×2), 610 (×2) |
| Tủ lạnh (vỏ): cao thùng | 1042 | 1568 | 2030 | 4 |  |
| Tủ giày: rộng thùng | 1060 | 1060 | 1135 | 4 | 1060 (×3) |
| Tủ giày: sâu thùng | 382.5 | 580 | 600 | 4 | 580 (×2) |
| Tủ giày: cao thùng | 500.5 | 1323.8 | 1500 | 4 |  |
| Tủ thấp: rộng thùng | 1060 | 1237.5 | 1237.5 | 3 | 1238 (×2) |
| Tủ thấp: sâu thùng | 280 | 280 | 379.5 | 3 | 280 (×2) |
| Tủ thấp: cao thùng | 807.5 | 845 | 845 | 3 | 845 (×2) |
| Kệ tivi: rộng thùng | 535.3 | 1730.9 | 2312.5 | 7 | 535 (×2), 1853 (×2) |
| Kệ tivi: sâu thùng | 485 | 485 | 495 | 7 | 485 (×6) |
| Kệ tivi: cao thùng | 167.8 | 349.8 | 2388 | 7 | 2388 (×2), 350 (×2) |
| Bàn đảo: rộng thùng | 1385.5 | 1385.5 | 1385.5 | 1 |  |
| Bàn đảo: sâu thùng | 748 | 748 | 748 | 1 |  |
| Bàn đảo: cao thùng | 759.5 | 759.5 | 759.5 | 1 |  |
| Lavabo: rộng thùng | 1921.5 | 1921.5 | 1921.5 | 1 |  |
| Lavabo: sâu thùng | 469.9 | 469.9 | 469.9 | 1 |  |
| Lavabo: cao thùng | 480 | 480 | 480 | 1 |  |

### Tab, bàn, hộc bàn
| Thông số | min | trung vị | max | số mẫu | hay gặp nhất |
|---|---|---|---|---|---|
| Tab (thùng): rộng mép ngoài 2 hông trong (chưa kể ốp/nóc nhô) | 327.6 | 367.6 | 582.6 | 5 |  |
| Tab (thùng): sâu | 335.5 | 347.5 | 380 | 5 | 336 (×2), 348 (×2) |
| Tab (thùng): cao thùng | 150 | 150 | 200 | 5 | 150 (×4) |
| Tab (thùng): sàn → mặt trên | 250 | 250 | 282.5 | 5 | 250 (×4) |
| Tab khung vát (CT-G): rộng | 647.4 | 647.4 | 647.4 | 2 | 647 (×2) |
| Tab khung vát: sâu | 450 | 450 | 450 | 2 | 450 (×2) |
| Tab khung vát: cao | 451.4 | 451.4 | 451.4 | 2 | 451 (×2) |
| Bàn học/trang điểm: sâu hộp | 317.8 | 443.5 | 560.1 | 7 | 444 (×2) |
| Bàn: cao hộp ngăn kéo | 150 | 150 | 168.5 | 7 | 150 (×5), 168 (×2) |
| Bàn: sàn → mặt trên | 746 | 750 | 750 | 7 | 750 (×6) |
| Hộc bàn: rộng | 457.5 | 482.5 | 673.8 | 6 | 482 (×3) |
| Hộc bàn: sâu | 302 | 337.8 | 480 | 6 | 338 (×2) |
| Hộc bàn: cao | 550.2 | 600 | 600 | 6 | 600 (×4) |
| Cao mặt hộc (tab + bàn) | 130 | 130.5 | 180.5 | 18 | 130 (×11), 148 (×6) |
| Cao mặt hộc (hộc bàn) | 228 | 252.7 | 252.8 | 12 | 253 (×8), 228 (×2) |

### Giường, vách đầu giường (đo theo cụm)
| Thông số | min | trung vị | max | số mẫu | hay gặp nhất |
|---|---|---|---|---|---|
| Giường: cạnh dài phủ bì | 2072.5 | 2107.5 | 2174.4 | 8 | 2174 (×3), 2072 (×2) |
| Giường: cạnh ngang phủ bì | 1670 | 1880 | 1960 | 8 | 1960 (×4), 1670 (×3) |
| Vạt: ngang | 1600 | 1798 | 1798 | 7 | 1798 (×4), 1600 (×3) |
| Vạt: dài | 1998 | 1998 | 2003 | 7 | 1998 (×4), 2003 (×3) |
| Mặt trên vạt cách đáy giường | 222 | 222 | 351 | 7 | 222 (×4), 351 (×3) |
| Cao đầu giường/vách gắn giường | 900 | 1012 | 1224 | 6 | 900 (×3), 1124 (×2) |
| Vách đầu giường/bàn: dày | 35 | 52.5 | 70 | 12 | 52 (×10) |
| Vách đầu giường/bàn: cao | 604 | 900 | 1100 | 12 | 900 (×9) |
| Vách đầu giường/bàn: rộng | 345.1 | 1379.9 | 4550 | 12 | 1380 (×3) |

### Hộc kéo (mọi loại)
| Thông số | min | trung vị | max | số mẫu | hay gặp nhất |
|---|---|---|---|---|---|
| Ray bi: dài thanh hông hộc | 400 | 450 | 500 | 16 | 400 (×6), 500 (×5), 450 (×5) |
| Ray bi: cao mặt hộc | 130.5 | 240 | 370.5 | 16 | 240 (×6), 197 (×3), 370 (×2) |
| Ray âm: dài thanh hông hộc | 240 | 390 | 490 | 46 | 390 (×15), 240 (×11), 490 (×6) |
| Ray âm: cao mặt hộc | 130 | 174.5 | 298 | 46 | 130 (×10), 253 (×8), 148 (×7) |
| Không rõ loại ray: cao mặt hộc | 148 | 299 | 380 | 13 | 368 (×4), 240 (×2), 228 (×2) |

## 3. Vật liệu và độ dày theo dự án (tên đúng như trong file; số = số tấm trong thùng + tấm rời)

| Dự án | Mã vật liệu / độ dày (số tấm) |
|---|---|
| CT-E | AC462SC01 / 17.5 (96), ván tận dụng / 17.5 (34), ván nhựa / 17.5 (23), AC9205S / 17.5 (14), AC462SC01 / 9.5 (14) |
| CT-F | VÂN GỖ / 17.5 (173), Color F06 / 17.5 (26), VÂN GỖ / 9.5 (20), 10101PL / 17.5 (7) |
| CT-D | BT122 / 17 (617), BT 02 / 17 (41) |
| CT-A | AC490 / 18 (95), AC490 / 9.5 (19), LL2251 / 18 (18), LK4454A / 18 (17), ACLK4454A / 18 (16), VÁN NHỰA / 18 (5); còn 2 loại lẻ dưới 3 tấm |
| CT-G | AC450FR / 18 (63), MS 277 / 18 (61), ván sơn / 18 (34), MS 259 / 18 (25), LL 2267 / 18 (18), LL-2277 / 18 (16), AC450FR / 17.5 (16), MS 259 / 17.5 (16), VÁN TẬN DỤNG / 17.5 (11), AC450FR / 9.5 (9), không gán / 20 (8), Resin Blue / 3 (8), ván sơn / 17.5 (5), LL 2267 / 5 (5), MS 277 / 9.5 (4), MS 259 / 9.5 (4), ván sơn / 25 (4), VÁN TẬN DỤNG / 18 (3); còn 1 loại lẻ dưới 3 tấm |
| CT-C | AC471SC03 / 17.5 (399), XƯƠNG VÁN TẬN DỤNG / 17.5 (136), AC472SC03 / 17.5 (127), 490 SC / 17.5 (105), PARC01 / 18 (31), AC471SC03 / 9.5 (21), AC101 / 12 (12), AC472SC03 / 9.5 (9), 490 SC / 9.5 (5); còn 1 loại lẻ dưới 3 tấm |
| CT-B | PLY-530 / 18 (339), XƯƠNG PLYWOOD / 18 (258), PARC48 1 MẶT / 18 (201), ván xương / 17.5 (151), 446 FR / 18 (85), PLY-530 / 9.5 (56), VÁN NHỰA 530 / 18 (24), 446 FR / 9.5 (15), PLY-530 / 25 (10); còn 5 loại lẻ dưới 3 tấm |

## 4. Quy luật đo được (nên đưa vào công cụ)

- 49/111 thùng có tấm đáy rộng = lọt lòng + 26 (2 đầu mộng × 13); 35/111 thùng đáy phủ hết bề rộng, hông đứng trên đáy.
- Khe giữa 2 cánh cạnh nhau: CT-A 3 mm (×14); CT-B 2 mm (×38); CT-C 2 mm (×3); CT-D 3 mm (×15); CT-E 2 mm (×7); CT-E 3 mm (×1); CT-F 2 mm (×14); CT-G 2 mm (×9).
- Thùng đáy phủ hết đặt trên chân rời cao 100 không có kiểu riêng trong SPEC: tạm ghi `bep_duoi` + `noc:"tam"`, C đã cộng chân.

## 5. Cần kiểm tra

- Định dạng SPEC chưa nói rõ C của `bep_duoi` có kể chân hay không. Mẫu ở đây: **C tính từ sàn, đã kể chân**.
- Loại ray lấy theo tên lớp của tấm hộc; mặt hộc bếp không có thùng gỗ trong file (có thể dùng giá inox) nên không ghi ray.
- Mẫu CT-A: cánh gia công ngoài, không có lỗ chén, chưa biết bên bản lề.
- Cao so với sàn của LAVABO (CT-B) và mặt sàn từng khu trong CT-B, CT-C là suy từ cao độ đặt trong file.
- Hướng trước của giường/vách chưa xác định: R lấy theo cạnh dài.
