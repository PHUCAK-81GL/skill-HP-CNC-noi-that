"""XEP_VAN.PY - Xep tam len kho van, xuat DXF cho CNC, Excel bang cat (cong thuc), PDF so do cat.
Dung: python xep_van.py TAM.json THU_MUC_RA [--khe 7] [--le 3]        Ngay viet: 2026-12-27
Tu kiem: khong chong, khe >= quy dinh, trong le, du tam, khong xoay ngang tam khoa van. Sai -> thoat ma 1.
"""
import json, os, re, sys, math, time, random, unicodedata
from collections import defaultdict
sys.stdout.reconfigure(encoding='utf-8')
G = os.path.dirname(os.path.abspath(__file__))
TC = json.load(open(os.path.join(G, '..', 'hp_noi_that_cnc', 'tieu_chuan.json'), encoding='utf-8'))
KW, KL = map(float, TC['van']['kho']); CHI = float(TC['dan_canh']['day'])

class To:
    """Mot to van, thuat toan MaxRects. Moi tam chiem w+khe, h+khe."""
    def __init__(s, le, khe): s.khe = khe; s.le = le; s.free = [(0., 0., KW - 2 * le + khe, KL - 2 * le + khe)]; s.o = []
    def tim(s, w, h, luat):
        b = None
        for x, y, fw, fh in s.free:
            if w <= fw + 1e-6 and h <= fh + 1e-6:
                k = (min(fw - w, fh - h), max(fw - w, fh - h)) if luat == 0 else ((y + h, x) if luat == 1 else (fw * fh - w * h, min(fw - w, fh - h)))
                if b is None or k < b[0]: b = (k, x, y)
        return b
    def dat(s, x, y, w, h):
        n = []
        for f in s.free:
            fx, fy, fw, fh = f
            if x >= fx + fw - 1e-9 or x + w <= fx + 1e-9 or y >= fy + fh - 1e-9 or y + h <= fy + 1e-9: n.append(f); continue
            if x > fx: n.append((fx, fy, x - fx, fh))
            if x + w < fx + fw: n.append((x + w, fy, fx + fw - x - w, fh))
            if y > fy: n.append((fx, fy, fw, y - fy))
            if y + h < fy + fh: n.append((fx, y + h, fw, fy + fh - y - h))
        n = list(dict.fromkeys(n))
        s.free = [a for a in n if not any(a != b and a[0] >= b[0] and a[1] >= b[1] and a[0] + a[2] <= b[0] + b[2] and a[1] + a[3] <= b[1] + b[3] for b in n)]

def mot_luot(ds, le, khe, luat):
    ts = []
    for t in ds:
        L, W = t['cat']; c = [(W + khe, L + khe, False)] + ([] if t['khoa_van'] else [(L + khe, W + khe, True)]); d = None
        for b in ts:
            for w, h, r in c:
                f = b.tim(w, h, luat)
                if f and (d is None or f[0] < d[0]): d = (f[0], b, f[1], f[2], w, h, r)
            if d: break
        if not d:
            b = To(le, khe); ts.append(b)
            for w, h, r in c:
                f = b.tim(w, h, luat)
                if f and (d is None or f[0] < d[0]): d = (f[0], b, f[1], f[2], w, h, r)
        _, b, x, y, w, h, r = d
        b.dat(x, y, w, h); b.o.append((t, x + le, y + le, w - khe, h - khe, r))
    return ts

def xep(tams, khe, le):
    nh = defaultdict(list); loi = []
    for t in tams:
        L, W = t['cat']; a, b = KL - 2 * le, KW - 2 * le
        if (L <= a and W <= b) or (not t['khoa_van'] and W <= a and L <= b): nh[(t['vl'], t['day'])].append(t)
        else: loi.append(t)
    kq = {}
    for k, ds in sorted(nh.items()):
        tot = None
        for key in (lambda t: -t['cat'][0] * t['cat'][1], lambda t: (-t['cat'][0], -t['cat'][1]), lambda t: (-t['cat'][1], -t['cat'][0]), lambda t: -max(t['cat'])):
            for luat in (0, 1, 2):
                r = mot_luot(sorted(ds, key=key), le, khe, luat)
                diem = (len(r), sum(w * h for _, _, _, w, h, _ in r[-1].o))   # it to nhat, to cuoi it hang nhat
                if tot is None or diem < tot[0]: tot = (diem, r)
        # tron ngau nhien (co hat giong co dinh -> ket qua lap lai duoc), dung khi cham can duoi
        can = math.ceil(sum((t['cat'][0] + khe) * (t['cat'][1] + khe) for t in ds) / ((KW - 2 * le + khe) * (KL - 2 * le + khe)) - 1e-9)
        rd = random.Random(1); T0 = time.time()
        goc = sorted(ds, key=lambda t: -t['cat'][0] * t['cat'][1])
        while tot[0][0] > can and time.time() - T0 < 6 and len(ds) > 2:
            m = rd.choice((.08, .2, .4)); mu = rd.choice((.5, 1, 1.5))
            r = mot_luot(sorted(goc, key=lambda t: -(t['cat'][0] ** mu) * t['cat'][1] * (1 + rd.uniform(-m, m))), le, khe, rd.randrange(3))
            diem = (len(r), sum(w * h for _, _, _, w, h, _ in r[-1].o))
            if diem < tot[0]: tot = (diem, r)
        kq[k] = tot[1]
    return kq, loi

def kiem(kq, loi, tams, khe, le):
    e = []; n = 0
    for k, ts in kq.items():
        for i, b in enumerate(ts, 1):
            n += len(b.o)
            for q, (t, x, y, w, h, r) in enumerate(b.o):
                if x < le - 1e-6 or y < le - 1e-6 or x + w > KW - le + 1e-6 or y + h > KL - le + 1e-6: e.append(f'vuot le: {k} to {i} {t["ten"]}')
                if r and t['khoa_van']: e.append(f'xoay van: {t["ten"]}')
                for t2, x2, y2, w2, h2, _ in b.o[q + 1:]:
                    if max(x2 - x - w, x - x2 - w2, y2 - y - h, y - y2 - h2) < khe - 1e-6: e.append(f'khe < {khe}: {k} to {i} {t["ten"]} / {t2["ten"]}')
    if n + len(loi) != len(tams): e.append(f'thieu tam: {n}+{len(loi)} / {len(tams)}')
    return e

def kd(s): s = unicodedata.normalize('NFD', s.replace('Đ', 'D').replace('đ', 'd')); return re.sub(r'[^A-Za-z0-9.]+', '_', ''.join(c for c in s if not unicodedata.combining(c))).strip('_')
def bd(o, p):
    """Toa do tam (x = van) -> toa do to (van doc theo 2440)."""
    t, x, y, w, h, r = o; L, W = t['cat']
    return (x + p[0], y + p[1]) if r else (x + W - p[1], y + p[0])

def ghi_dxf(kq, d):
    n = 0; ml = {'KHO_VAN': 8, 'CAT_BIEN': 7}; mau = [1, 2, 3, 4, 5, 6, 30, 140, 200]
    def file(f, k, i, b, mat):
        lat = (lambda p: (KW - p[0], p[1])) if mat == 'B' else (lambda p: p); E = []; lop = {'KHO_VAN', 'CAT_BIEN'}
        def pl(l, ps):
            lop.add(l); E.append(f'0\nPOLYLINE\n8\n{l}\n66\n1\n70\n1\n10\n0\n20\n0\n30\n0\n')
            for p in ps: E.append('0\nVERTEX\n8\n%s\n10\n%.3f\n20\n%.3f\n30\n0\n' % (l, *lat(p)))
            E.append(f'0\nSEQEND\n8\n{l}\n')
        pl('KHO_VAN', [(0, 0), (KW, 0), (KW, KL), (0, KL)])
        for o in b.o:
            if mat == 'A': pl('CAT_BIEN', [bd(o, p) for p in o[0]['bien']])
            else: pl('BIEN_THAM_CHIEU', [bd(o, p) for p in o[0]['bien']])
            for c in o[0]['ct']:
                if c['mat'] != mat: continue
                if 'pts' in c: pl(kd(c['lop']), [bd(o, p) for p in c['pts']])
                else:
                    l = kd(c['lop']); lop.add(l); p = lat(bd(o, c['tron'][:2])); E.append('0\nCIRCLE\n8\n%s\n10\n%.3f\n20\n%.3f\n30\n0\n40\n%.3f\n' % (l, *p, c['tron'][2]))
        L = ''.join('0\nLAYER\n2\n%s\n70\n0\n62\n%d\n6\nCONTINUOUS\n' % (l, ml.setdefault(l, mau[len(ml) % 9])) for l in sorted(lop))
        open(f, 'w', encoding='ascii').write('0\nSECTION\n2\nHEADER\n9\n$ACADVER\n1\nAC1009\n9\n$INSUNITS\n70\n4\n0\nENDSEC\n0\nSECTION\n2\nTABLES\n0\nTABLE\n2\nLAYER\n70\n%d\n%s0\nENDTAB\n0\nENDSEC\n0\nSECTION\n2\nENTITIES\n%s0\nENDSEC\n0\nEOF\n' % (len(lop), L, ''.join(E)))
    os.makedirs(d, exist_ok=True)
    for k, ts in kq.items():
        for i, b in enumerate(ts, 1):
            ten = os.path.join(d, f'{kd(k[0])}_{k[1]:g}_to{i:02d}'); file(ten + '_A.dxf', k, i, b, 'A'); n += 1
            if any(c['mat'] == 'B' for o in b.o for c in o[0]['ct']): file(ten + '_B.dxf', k, i, b, 'B'); n += 1
    return n

def ghi_excel(kq, loi, tams, f, ten):
    from openpyxl import Workbook
    from openpyxl.styles import Font, Alignment, PatternFill, Border, Side
    wb = Workbook(); w = wb.active; w.title = 'TAM'; A = 'Arial'; s = Side(style='thin', color='999999'); B = Border(s, s, s, s); hd = PatternFill('solid', fgColor='D9E1F2')
    w['A1'] = f'BẢNG CẮT VÁN - {ten}'; w['A1'].font = Font(name=A, bold=True, size=13)
    w['A2'] = 'Dày chỉ (mm)'; w['D2'] = CHI; w['E2'] = 'Cạnh D/T dán chỉ trừ vào RỘNG; cạnh L/R trừ vào DÀI (dài = chiều vân)'
    H = ['STT', 'Tên tấm', 'Vật liệu', 'Dày', 'Dài HT', 'Rộng HT', 'Chỉ D', 'Chỉ T', 'Chỉ L', 'Chỉ R', 'Dài CẮT', 'Rộng CẮT', 'm² cắt', 'Chỉ dán (m)', 'Tờ số', 'Mã tấm']
    def hang(ws, r, v, dam=False):
        for c, x in enumerate(v, 1):
            q = ws.cell(r, c, x); q.font = Font(name=A, size=10, bold=dam); q.border = B
            if dam: q.fill = hd; q.alignment = Alignment(horizontal='center', vertical='center', wrap_text=True)
    hang(w, 4, H, True); vt = {o[0]['id']: i for ts in kq.values() for i, b in enumerate(ts, 1) for o in b.o}
    ds = sorted(tams, key=lambda t: (t['vl'], t['day'], t['ten'])); r = 4
    for n, t in enumerate(ds, 1):
        r += 1; hang(w, r, [n, t['ten'], t['vl'], t['day'], *t['ht'], *[int(c in t['dan']) for c in 'DTLR'], f'=E{r}-(I{r}+J{r})*$D$2', f'=F{r}-(G{r}+H{r})*$D$2',
                     f'=K{r}*L{r}/1000000', f'=((G{r}+H{r})*E{r}+(I{r}+J{r})*F{r})/1000', vt.get(t['id'], 'QUÁ KHỔ'), t['id']])
        for c in 'MN': w[f'{c}{r}'].number_format = '0.00'
    for c, x in zip('ABCDEFGHIJKLMNOP', [6, 42, 18, 7, 9, 9, 6, 6, 6, 6, 9, 9, 9, 10, 9, 8]): w.column_dimensions[c].width = x
    w.freeze_panes = 'C5'; w.auto_filter.ref = f'A4:P{r}'
    v = wb.create_sheet('TONG HOP'); v['A1'] = 'TỔNG HỢP VÁN'; v['A1'].font = Font(name=A, bold=True, size=13)
    hang(v, 3, ['Vật liệu', 'Dày', 'Số tấm', 'm² cắt', 'Chỉ dán (m)', 'Số tờ', 'm² ván', '% sử dụng'], True)
    q = 3
    for k, ts in kq.items():
        q += 1; R = lambda c: f'TAM!${c}$5:${c}${r}'
        hang(v, q, [k[0], k[1], f'=COUNTIFS({R("C")},A{q},{R("D")},B{q})', f'=SUMIFS({R("M")},{R("C")},A{q},{R("D")},B{q})', f'=SUMIFS({R("N")},{R("C")},A{q},{R("D")},B{q})', len(ts), f'=F{q}*{KW:g}*{KL:g}/1000000', f'=D{q}/G{q}'])
        for c in 'DEG': v[f'{c}{q}'].number_format = '0.00'
        v[f'H{q}'].number_format = '0.00%'
    q += 1; hang(v, q, ['TỔNG', '', *[f'=SUM({c}4:{c}{q-1})' for c in 'CDEFG'], f'=D{q}/G{q}'], True); v[f'H{q}'].number_format = '0.00%'
    for c in 'DEG': v[f'{c}{q}'].number_format = '0.00'
    # phu kien
    bl = defaultdict(int); ray = defaultdict(int); ch = 0
    for t in tams:
        if t.get('ban_le'): bl[t['ban_le'][0]] += t['ban_le'][1]
        if t.get('ray'): ray[t['ray']] += 1
        ch += sum(c['lop'] == 'ABF_D5' for c in t['ct'])
    q += 2; hang(v, q, ['PHỤ KIỆN', 'SL', 'Đơn vị'], True)
    for a, b, c in [(f'Bản lề loại {k} ({TC["ban_le"]["loai"][k]})', n, 'cái') for k, n in sorted(bl.items())] + [(f'Ray {k}', n, 'bộ') for k, n in sorted(ray.items())] + ([('Chốt đỡ đợt D5', ch, 'cái')] if ch else []):
        q += 1; hang(v, q, [a, b, c])
    v.column_dimensions['A'].width = 40
    for c in 'BCDEFGH': v.column_dimensions[c].width = 12
    wb.save(f)

def ghi_pdf(kq, f, ten):
    import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
    from matplotlib.backends.backend_pdf import PdfPages
    plt.rcParams['font.family'] = 'Arial'; al = [(k, i, len(ts), b) for k, ts in kq.items() for i, b in enumerate(ts, 1)]
    with PdfPages(f) as P:
        for z in range(0, len(al), 4):
            fig, ax = plt.subplots(1, 4, figsize=(16.54, 11.69)); fig.subplots_adjust(.01, .01, .99, .9, .02); fig.suptitle(f'SƠ ĐỒ CẮT VÁN - {ten}', fontsize=12)
            for a, it in zip(ax, al[z:z + 4] + [None] * 4):
                a.axis('off')
                if not it: continue
                k, i, m, b = it; a.set_aspect('equal'); a.set_xlim(-10, KW + 10); a.set_ylim(-10, KL + 10)
                a.add_patch(plt.Rectangle((0, 0), KW, KL, fc='#eee', ec='k', lw=.8)); sd = sum(o[3] * o[4] for o in b.o) / KW / KL
                a.set_title(f'{k[0]} - {k[1]:g}\nTờ {i}/{m} - {sd:.0%}', fontsize=8)
                for o in b.o:
                    t, x, y, w, h, r = o; a.add_patch(plt.Polygon([bd(o, p) for p in t['bien']], fc='white', ec='k', lw=.5)); L, W = t['cat']
                    for c in t['ct']:
                        if 'pts' in c: a.add_patch(plt.Polygon([bd(o, p) for p in c['pts']], fill=False, ec='#2a6fbb' if c['mat'] == 'A' else '#bb7a2a', lw=.3))
                        else: a.add_patch(plt.Circle(bd(o, c['tron'][:2]), c['tron'][2], fill=False, ec='#2a6fbb' if c['mat'] == 'A' else '#bb7a2a', lw=.3))
                    for c, q in {'D': ((0, 0), (L, 0)), 'T': ((0, W), (L, W)), 'L': ((0, 0), (0, W)), 'R': ((L, 0), (L, W))}.items():
                        if c in t['dan']: p1, p2 = bd(o, q[0]), bd(o, q[1]); a.plot([p1[0], p2[0]], [p1[1], p2[1]], 'r-', lw=1)
                    n = f"{t['id']}. {t['ten'].split('_', 1)[-1]}"; cz = f'{L:g}x{W:g}'; dai = max(w, h); s = 8 if min(w, h) > 90 else 5
                    a.text(x + w / 2, y + h / 2, n + ('\n' if min(w, h) > 90 else ' - ') + cz, ha='center', va='center', rotation=90 if h > w else 0, fontsize=min(s, dai / (len(n) + 2) / 3 if dai else s), clip_on=True)
            P.savefig(fig); plt.close(fig)

def main(a):
    g = lambda k, m: float(a[a.index(k) + 1]) if k in a else float(m)
    khe, le = g('--khe', TC['nesting']['khe']), g('--le', TC['nesting']['le']); d = a[1]; J = json.load(open(a[0], encoding='utf-8')); T = J['tam']; ten = J.get('du_an') or 'DU AN'
    for t in T:
        xs, ys = zip(*t['bien'])
        if abs(max(xs) - min(xs) - t['cat'][0]) > .1 or abs(max(ys) - min(ys) - t['cat'][1]) > .1: sys.exit(f'LOI bien khac kich thuoc cat: {t["ten"]}')
    kq, loi = xep(T, khe, le); e = kiem(kq, loi, T, khe, le); os.makedirs(d, exist_ok=True)
    n = ghi_dxf(kq, os.path.join(d, 'DXF')); ghi_excel(kq, loi, T, os.path.join(d, 'BANG CAT.xlsx'), ten); ghi_pdf(kq, os.path.join(d, 'SO DO CAT.pdf'), ten)
    print(f'{len(T)} tam, {sum(map(len, kq.values()))} to van, {n} file DXF')
    for k, ts in kq.items(): print(f'  {k[0]} {k[1]:g}: {len(ts)} to, {sum(o[3]*o[4] for b in ts for o in b.o)/len(ts)/KW/KL:.0%}')
    for t in loi: print('  QUA KHO, chua xep:', t['ten'], t['cat'])
    print('KIEM:', 'DAT' if not e else 'SAI'); [print('  ', x) for x in e[:15]]
    return 1 if e or loi else 0
if __name__ == '__main__':
    if len(sys.argv) < 3: sys.exit(__doc__)
    sys.exit(main(sys.argv[1:]))
