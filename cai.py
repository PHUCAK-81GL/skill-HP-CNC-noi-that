"""CAI.PY - Cai plugin HP Noi That CNC vao SketchUp 2023. Ngay viet 2026-12-27
  python cai.py          chi xem truoc, khong ghi gi
  python cai.py --cai    chep plugin; ban cu (neu co) duoc giu trong _backup canh file nay
"""
import json, os, re, shutil, sys, time
sys.stdout.reconfigure(encoding='utf-8')
K = os.path.dirname(os.path.abspath(__file__)); T = os.path.join(K, 'cong-cu'); N = 'hp_noi_that_cnc'
D = os.path.join(os.environ.get('APPDATA', ''), 'SketchUp', 'SketchUp 2023', 'SketchUp', 'Plugins')
if not os.path.isdir(D): sys.exit('Khong thay thu muc Plugins cua SketchUp 2023: ' + D)
for m in ('openpyxl', 'matplotlib'):
    try: __import__(m)
    except ImportError: print('THIEU thu vien Python:', m, '-> pip install', m)
print('Tu  :', T); print('Vao :', D)
cu = [x for x in (N + '.rb', N) if os.path.exists(os.path.join(D, x))]
print('Ban dang cai:', cu or 'chua co')
if '--cai' not in sys.argv: sys.exit('Moi xem truoc. Them --cai de cai that.')
if cu:
    b = os.path.join(K, '_backup', time.strftime('%y%m%d-%H%M%S')); os.makedirs(b)
    for x in cu:
        p = os.path.join(D, x); (shutil.copytree if os.path.isdir(p) else shutil.copy2)(p, os.path.join(b, x))
    print('Da giu ban cu:', b)
shutil.copy2(os.path.join(T, N + '.rb'), D); shutil.copytree(os.path.join(T, N), os.path.join(D, N), dirs_exist_ok=True)
# ban cai nam ngoai skill nen ghi duong dan day du toi anh van
f = os.path.join(D, N, 'tieu_chuan.json'); s = open(f, encoding='utf-8').read()
v = json.dumps(os.path.join(K, 'thu-vien', 'vat-lieu').replace('\\', '/'), ensure_ascii=False)
s = re.sub(r'"kho_vat_lieu": "[^"]*"', lambda _: '"kho_vat_lieu": ' + v, s); json.loads(s); open(f, 'w', encoding='utf-8').write(s)
print('DA CAI XONG - khoi dong lai SketchUp')
