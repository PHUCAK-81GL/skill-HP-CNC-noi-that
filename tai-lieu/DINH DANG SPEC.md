# Định dạng dữ liệu chung (hợp đồng giữa các công cụ)

## 1. SPEC tủ (đầu vào, JSON) — gốc = góc trước-trái-dưới, X phải, Y vào lưng, Z lên
```json
{"du_an":"TEN","t":17.5,"hau":9.5,"vl":{"than":"AC462SC01","canh":"AC9205S","hau":"AC462SC01","chan":"AC462SC01"},
 "tu":[{"ten":"TỦ ÁO 1_T1","goc":[0,0,0],"R":1250,"S":580,"C":2000,
   "kieu":"dung","chan":80,"noc":"tam","xuong_chan":true,
   "khoang":[
     {"r":807,"dot":[950],"canh":2},
     {"r":null,"dot_cd":[380],"hoc":[{"cao":370,"ray":"ray_bi","dai":500}],"canh":1}
   ]}]}
```
- `R,S,C`: phủ bì thùng, KHÔNG kể dày cánh. `kieu`: `dung` (hông xuống đất, đáy/nóc giữa 2 hông) · `bep_duoi` (đáy phủ hết bề rộng, hông đứng trên đáy, nóc là 2 bạ 70) · `treo` (như dung nhưng chan=0).
- `noc`: `tam` | `ba` (2 thanh giằng cao `ba_cao`, mặc định 70). `do_day`: cao khung kê đáy cho thùng chồng (30).
- `khoang`: trái→phải theo người nhìn; `r` = lọt lòng, `null` = chia đều phần còn lại. `dot`: cao độ MẶT DƯỚI đợt di động, `dot_cd`: đợt cố định (ghép mộng), tính từ mặt trên đáy. Số nguyên N thay mảng = N đợt chia đều.
- `hoc`: hộc kéo từ dưới lên, `cao` = cao mặt hộc. `canh`: 0|1|2 cánh phủ phần còn lại phía trên hộc; `ban_le`: "T"|"P" cho 1 cánh. `canh_chung` ở cấp tủ: true = bỏ cánh theo khoang.
- `noc_ha`: nóc hạ xuống so với đỉnh hông (= t thì tự thêm CHỈ NÓC rộng `chi_noc`, mặc định 50). `moc_tay` (trong khoang có hộc): thanh móc tay 50, chừa 26 trên mặt hộc; đặt `dot_cd` ngang mép trên thanh. Thanh không mộng: tự chạy liền qua xắn khi khoang bên cùng cao độ, tự khoét hông khi có thùng khác trong SPEC áp sát. Không dùng chung với `lot`.
- `giap`: "T" | "P" | "TP" = hông đó giáp nẹp, gia giảm hoặc tủ không có trong SPEC → khoét hông, móc tay và len chân chạy ra hết mặt ngoài. Thùng trong cùng SPEC thì plugin tự nhận; len chân các thùng kề, cùng mặt trước, cùng chân là 1 thanh liền (tối đa 2434, quá thì nối tại mép thùng).
- `xoay`: góc xoay quanh Z của cả tủ (độ). `van_tron` (cấp dự án): mã ván không vân, được xoay 90 khi xếp. `anh_vl`: {mã: đường dẫn ảnh vân}.
- `thung_hoc` (trong khoang, giấu SAU cánh): `{"cao":533,"cot":2,"tang":2,"ray":"ray_bi"}` = thùng hộc lót, lùi 70, thụt mỗi bên 45 tránh bản lề; `cao` tính từ mặt trên đáy. Cánh vẫn phủ hết khoang.
- `dau_lo` (chỉ `bep_duoi`): "T" | "P" | "TP" = đầu đáy lộ ra ngoài thì dán chỉ; mặc định đáy bếp chỉ dán trước + sau.
- Khóa lạ, kiểu lạ, tên tủ trùng → plugin báo lỗi, không dựng. Ghi chú riêng thì đặt tên khóa bắt đầu bằng `_`.
- `khe`: khe cánh, mặc định 2. `lot`: true = cánh lọt lòng. `ho_dinh`: hở từ đỉnh thùng xuống đỉnh cánh (bếp dưới 21.5 để thọc tay).

## 2. TAM.JSON (đầu ra SketchUp → đầu vào xếp ván/DXF/Excel)
```json
{"du_an":"TEN","tam":[{"id":1,"ten":"TỦ ÁO 1_T1_ĐÁY","vl":"AC462SC01","day":17.5,"ht":[1241,553],"cat":[1241,552],
  "khoa_van":true,"dan":["T"],"bien":[[x,y],...],
  "ct":[{"lop":"ABF_DOGBONE","mat":"A","sau":14,"kin":true,"pts":[[x,y],...]},{"lop":"ABF_D35","mat":"A","sau":13,"tron":[cx,cy,r]}]}]}
```
- Tọa độ đã trừ chỉ (kích thước CẮT), gốc (0,0) góc dưới trái, trục X = chiều dài/chiều vân. `ht` hoàn thiện, `cat` cắt.
- `dan`: cạnh dán chỉ: D (dưới, y=0), T (trên), L (trái, x=0), R (phải). `mat`: "A" gia công mặt trên; "B" mặt dưới (phải lật tấm).
- `ct` có thể vượt biên tấm (rãnh qua đầu 3 mm): hợp lệ. `kin:false` = đường hở.
