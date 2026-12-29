"""HPNT.PY - Lenh ngan de Claude dieu khien plugin HP Noi That CNC trong SketchUp (cong 9876). Ngay viet 2026-12-27
  python hpnt.py nap                         nap lai plugin tu thu muc nay (khong can cai)
  python hpnt.py dung SPEC.json [--moi]      dung tu; --moi: mo file trong truoc (khong dong file dang sua)
  python hpnt.py kiem                        kiem chong nhau, qua kho, sua tay, va cham mo canh
  python hpnt.py xuat THU_MUC [--skp TEN]    kiem truoc (tam sua tay -> dung lai), ghi TAM.json + chay xep_van.py + luu ban .skp
  python hpnt.py anh FILE.png [iso|front]    chup anh
"""
import json, os, re, sys, subprocess
G = os.path.dirname(os.path.abspath(__file__)).replace('\\', '/')
sys.path.insert(0, G)
from su_call import call
sys.stdout.reconfigure(encoding='utf-8')
def rb(code):
    r = call('eval_ruby', {'code': code})
    if not r.get('ok'): sys.exit('LOI: %s\n%s' % (r.get('error'), '\n'.join(r.get('backtrace', [])[:4])))
    return r['result']['value']
def nap():
    # gui noi dung file (duong dan co dau khong load truc tiep duoc)
    rb("module HP; module NoiThat; remove_const(:DIR) if const_defined?(:DIR, false); DIR = %s; @tc = nil; end; end" % json.dumps(G + '/hp_noi_that_cnc', ensure_ascii=False))
    for f in ('tinh', 've', 'kiem'): rb(open(f'{G}/hp_noi_that_cnc/{f}.rb', encoding='utf-8').read())
def co(): return rb("defined?(HP::NoiThat::Tinh) ? 1 : 0") == 1
def main(a):
    if not a: print(__doc__); return
    c = a[0]
    if c == 'nap' or not co(): nap()
    q = lambda s: json.dumps(os.path.abspath(s).replace('\\', '/'), ensure_ascii=False)
    if c == 'dung':
        if '--moi' in a:
            if rb('Sketchup.active_model.modified?'): sys.exit('File dang mo chua luu - hay luu truoc.')
            rb('Sketchup.file_new; m = Sketchup.active_model; m.entities.clear!; m.definitions.purge_unused; m.materials.purge_unused; m.options["UnitsOptions"]["LengthUnit"] = 2; 1')
        r = rb('HP::NoiThat.dung_file(%s)' % q(a[1])); print('So tam', r['so_tam']); [print(' !', x) for x in r['canh_bao']]
    elif c == 'kiem':
        r = rb('HP::NoiThat.kiem'); print('So tam', r['so_tam'])
        for k in ('chong', 'qua_kho', 'sua_tay', 'va_mo_canh'): print(k, len(r[k])); [print('   ', x) for x in r[k][:12]]
    elif c == 'xuat':
        k = rb('HP::NoiThat.kiem')
        for n in ('chong', 'qua_kho', 'va_mo_canh'):
            if k[n]: print('CANH BAO', n, len(k[n]), k[n][:5])
        if not k['so_tam']: sys.exit('Mo hinh khong co tam nao cua plugin.')
        if k['sua_tay']: sys.exit('DUNG: %d tam bi sua tay, so lieu cat khong con dung (sua SPEC roi dung lai): %s' % (len(k['sua_tay']), k['sua_tay'][:8]))
        d = os.path.abspath(a[1]); os.makedirs(d, exist_ok=True)
        if '--skp' in a:
            f = os.path.join(d, a[a.index('--skp') + 1] + '.skp')
            if os.path.exists(f): sys.exit('Da co file, khong ghi de, chua xuat gi: ' + f)
        cu = [f for f in ('TAM.json', 'BANG CAT.xlsx', 'SO DO CAT.pdf', 'DXF') if os.path.exists(os.path.join(d, f))]
        if cu:   # khong de lan DXF cu voi moi
            import time, shutil; bk = os.path.join(d, '_backup', time.strftime('%y%m%d-%H%M%S')); os.makedirs(bk)
            for f in cu: shutil.move(os.path.join(d, f), bk)
            print('Ban cu da chuyen vao', bk)
        print('Da xuat', rb('HP::NoiThat.xuat_tam(%s)' % q(d + '/TAM.json')), 'tam')
        if '--skp' in a:
            print('Luu skp:', rb('Sketchup.active_model.save(%s)' % q(f)))
        sys.exit(subprocess.call([sys.executable, G + '/python/xep_van.py', d + '/TAM.json', d]))
    elif c == 'anh':
        r = call('screenshot', {'view': a[2] if len(a) > 2 else 'iso', 'path': os.path.abspath(a[1]), 'width': 1600, 'height': 1000}); print(r.get('result', r))
if __name__ == '__main__': main(sys.argv[1:])
