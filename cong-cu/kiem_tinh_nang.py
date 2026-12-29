"""KIEM_TINH_NANG.PY - Thu moi tinh nang SPEC cua plugin HP Noi That CNC. Moi ca: dung -> kiem -> mong -> khung bao -> Undo ve trong.
Dung: python kiem_tinh_nang.py [--nguon: nap ma trong thu muc nay thay ban da cai]   (SketchUp dang mo file TRONG, chua luu gi). Ngay viet: 2026-12-27"""
import sys, json, os
G = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, G)
import hpnt as H
from su_call import call
MONG = open(G + '/kiem_mong.rb', encoding='utf-8').read()
KHOET = open(G + '/kiem_khoet.rb', encoding='utf-8').read()
def tu(**k): return {**{'ten': 'A', 'R': 1200, 'S': 580, 'C': 2000}, **k}
def sp(*t, **k): return {**{'du_an': 'THU', 't': 17.5, 'hau': 9.5, 'vl': {'than': 'V1', 'canh': 'V2'}, 'tu': list(t)}, **k}
q = lambda o: json.dumps(json.dumps(o, ensure_ascii=False), ensure_ascii=False).replace('#', '\\#')
def rb(c):
    r = call('eval_ruby', {'code': c}); return (True, r['result']['value']) if r.get('ok') else (False, str(r.get('error')))
XOA = 'm=Sketchup.active_model; m.start_operation("xoa",true); m.entities.clear!; m.definitions.purge_unused; m.commit_operation; HP::NoiThat.cac_tam.size'
DO = '''ds=HP::NoiThat.cac_tam.map{|e,t| [e.get_attribute('HP_CAT','vt'), *HP::NoiThat.hop(e,t), JSON.parse(e.get_attribute('HP_CAT','du_lieu'))]}
ds.map{|v,a,b,j| {'vt'=>v,'a'=>a.map{|x|x.round(2)},'b'=>b.map{|x|x.round(2)},'dan'=>j['dan'],'vl'=>j['vl'],'day'=>j['day'],'kv'=>j['khoa_van'],'coc'=>j['ct'].count{|c|c['lop']=='ABF_D35'},'cocB'=>j['ct'].count{|c|c['lop']=='ABF_D35'&&c['mat']!='A'},'ray'=>j['ray'],'bl'=>j['ban_le']}}'''
def dem(d, s): return sum(x['vt'].startswith(s) for x in d)
def tim(d, s): return [x for x in d if x['vt'].startswith(s)]
def lentruoc(d): return sorted((x['a'][0], x['b'][0]) for x in tim(d, 'LEN') if abs(x['a'][1]) < .1 and x['b'][1] - x['a'][1] < 20)
def moc(d): return sorted((x['a'][0], x['b'][0]) for x in tim(d, 'MÓC TAY'))
def gan(a, b): return len(a) == len(b) and all(abs(p - q) < .1 for m, n in zip(a, b) for p, q in zip(m, n))
MT = {'hoc': [{'cao': 200}], 'moc_tay': True}
K2 = [{'r': 600}, {'r': None}]
DUNG = [  # ten ca, SPEC, bao mong doi (None = khong do), dieu kien them
 ('tu dung don gian', sp(tu()), (1200, 580, 2000), lambda d: dem(d, 'HÔNG') == 2 and dem(d, 'CÁNH') == 0),
 ('bep duoi', sp(tu(kieu='bep_duoi', S=600, C=870, chan=100, khe=3, ho_dinh=30, khoang=[{'r': None, 'canh': 2}])), (1200, 617.5, 870), lambda d: dem(d, 'BẠ') == 2 and abs(max(x['b'][2] for x in tim(d, 'CÁNH')) - 840) < .1),
 ('bep duoi dau lo phai', sp(tu(kieu='bep_duoi', S=600, C=870, chan=100, dau_lo='P')), None, lambda d: sorted(tim(d, 'ĐÁY')[0]['dan']) == ['D', 'R', 'T']),
 ('tu treo', sp(tu(kieu='treo', S=380, C=900, goc=[0, 0, 1500], khoang=[{'canh': 2}])), (1200, 397.5, 900), lambda d: dem(d, 'LEN') == 0 and min(x['a'][2] for x in d) > 1499),
 ('noc ba o tu dung', sp(tu(noc='ba', khoang=K2)), (1200, 580, 2000), lambda d: dem(d, 'NÓC') == 0 and dem(d, 'BẠ') == 4),
 ('noc ha + chi noc + do day', sp(tu(noc_ha=17.5, do_day=30, C=590)), (1200, 580, 590), lambda d: dem(d, 'CHỈ NÓC') == 1 and dem(d, 'ĐỠ ĐÁY') >= 3),
 ('chia deu 3 khoang', sp(tu(R=1800, khoang=[{}, {}, {}])), (1800, 580, 2000), lambda d: dem(d, 'XẮN') == 2),
 ('dot di dong theo so', sp(tu(khoang=[{'dot': 3}])), None, lambda d: sum(x['vt'] == 'ĐỢT' for x in d) == 3),
 ('dot co dinh theo cao do', sp(tu(khoang=[{'dot_cd': [500, 1000]}])), None, lambda d: dem(d, 'ĐỢT CĐ') == 2),
 ('hoc ray bi + moc tay + canh', sp(tu(khoang=[{'r': 500, 'hoc': [{'cao': 200}, {'cao': 200}], 'moc_tay': True, 'canh': 1}, {}])), None, lambda d: dem(d, 'MẶT HỘC') == 2 and dem(d, 'MÓC TAY') == 1 and sum(bool(x['ray']) for x in d) == 2),
 ('hoc ray am bep', sp(tu(kieu='bep_duoi', S=600, C=870, chan=100, khoang=[{'r': None, 'hoc': [{'cao': 370, 'ray': 'ray_am'}, {'cao': 370, 'ray': 'ray_am'}]}])), None, lambda d: any('ray_am' in (x['ray'] or '') for x in d)),
 ('1 canh ban le trai', sp(tu(R=500, khoang=[{'canh': 1, 'ban_le': 'T'}])), None, lambda d: tim(d, 'CÁNH')[0]['vt'] == 'CÁNH T' and tim(d, 'CÁNH')[0]['coc'] == 4),
 ('1 canh ban le phai', sp(tu(R=500, khoang=[{'canh': 1, 'ban_le': 'P'}])), None, lambda d: tim(d, 'CÁNH')[0]['vt'] == 'CÁNH P'),
 ('canh phu nua o vach giua', sp(tu(khoang=[{'canh': 1}, {'canh': 1, 'ban_le': 'T'}])), None, lambda d: [x['bl'][0] for x in tim(d, 'CÁNH')] == ['A', 'B']),
 ('canh_chung bo canh', sp(tu(canh_chung=True, khoang=[{'canh': 2}])), None, lambda d: dem(d, 'CÁNH') == 0),
 ('khe canh 4', sp(tu(khe=4, khoang=[{'canh': 2}])), None, lambda d: abs(sorted(tim(d, 'CÁNH'), key=lambda x: x['a'][0])[1]['a'][0] - sorted(tim(d, 'CÁNH'), key=lambda x: x['a'][0])[0]['b'][0] - 4) < .1),
 ('canh lot long', sp(tu(lot=True, khoang=[{'canh': 2, 'dot': 2}])), (1200, 580, 2000), lambda d: tim(d, 'CÁNH')[0]['bl'][0] == 'C'),
 ('canh lot long + hoc', sp(tu(lot=True, khoang=[{'hoc': [{'cao': 250}], 'canh': 2}])), (1200, 580, 2000), None),
 ('thung hoc 1x1', sp(tu(khoang=[{'canh': 2, 'thung_hoc': {'cao': 250}}])), None, lambda d: dem(d, 'MẶT HỘC TRONG') == 1),
 ('thung hoc 2x2 ray am + dot', sp(tu(khoang=[{'canh': 2, 'dot': [1200], 'thung_hoc': {'cao': 533, 'cot': 2, 'tang': 2, 'ray': 'ray_am'}}])), None, lambda d: dem(d, 'MẶT HỘC TRONG') == 4 and dem(d, 'THÙNG HỘC MÓC TAY') == 2),
 ('thung hoc khoang phai', sp(tu(R=1800, khoang=[{'canh': 2}, {'canh': 2, 'thung_hoc': {'cao': 250}}])), None, None),
 ('xoay 90', sp(tu(xoay=90, goc=[3000, 0, 0], khoang=[{'canh': 2}])), (597.5, 1200, 2000), None),
 ('xoay 45', sp(tu(xoay=45, khoang=[{'canh': 2, 'dot': 2}])), None, None),
 ('van tron', sp(tu(khoang=[{'canh': 2}]), van_tron=['V1']), None, lambda d: all(x['kv'] == (x['vl'] != 'V1') for x in d)),
 ('khong hau, khong khung chan', sp(tu(hau=False, khung_chan=False)), (1200, 553, 2000) and None, lambda d: dem(d, 'HẬU') == 0 and dem(d, 'LEN') == 0),
 ('hau rong chia doi', sp(tu(R=2300, khoang=K2 and [{}, {}])), None, lambda d: dem(d, 'HẬU') == 2),
 ('van 17 hau 17', sp(tu(khoang=[{'canh': 2}]), t=17, hau=17), (1200, 597, 2000), None),
 ('van 18', sp(tu(khoang=[{'hoc': [{'cao': 200}], 'canh': 2}]), t=18), (1200, 598, 2000), None),
 ('canh day khac than', sp(tu(khoang=[{'canh': 2}]), t_canh=20), (1200, 600, 2000), lambda d: tim(d, 'CÁNH')[0]['day'] == 20),
 ('2 tu cung luc: len chan 1 thanh lien', sp(tu(), tu(ten='B', goc=[1200, 0, 0])), (2400, 580, 2000), lambda d: gan(lentruoc(d), [(17.5, 2382.5)])),
 ('3 tu qua kho van: len chan noi tai mep thung', sp(tu(), tu(ten='B', goc=[1200, 0, 0]), tu(ten='C', goc=[2400, 0, 0])), (3600, 580, 2000), lambda d: gan(lentruoc(d), [(17.5, 2400), (2400, 3582.5)])),
 ('2 tu khac chan', sp(tu(), tu(ten='B', goc=[1200, 0, 0], chan=100)), None, lambda d: gan(lentruoc(d), [(17.5, 1200), (1200, 2382.5)])),
 ('2 tu cach nhau: khong khoet', sp(tu(), tu(ten='B', goc=[1300, 0, 0])), None, lambda d: gan(lentruoc(d), [(17.5, 1182.5), (1317.5, 2482.5)])),
 ('moc tay hong lo: ti trong long', sp(tu(R=500, khoang=[MT])), None, lambda d: gan(moc(d), [(17.5, 482.5)])),
 ('moc tay 2 khoang cung cao: 1 thanh qua xan', sp(tu(khoang=[MT, MT])), None, lambda d: gan(moc(d), [(17.5, 1182.5)])),
 ('moc tay 2 khoang khac cao: 2 thanh', sp(tu(khoang=[{'r': 573.75, **MT}, {'hoc': [{'cao': 260}], 'moc_tay': True}])), None, lambda d: gan(moc(d), [(17.5, 591.25), (608.75, 1182.5)])),
 ('moc tay 2 tu ap sat', sp(tu(khoang=[{'r': 600}, MT]), tu(ten='B', goc=[1200, 0, 0], C=477.5, khoang=[MT])), None, lambda d: gan(moc(d), [(635, 1200), (1200, 2382.5)])),
 ('giap 2 ben (nep, gia giam)', sp(tu(giap='TP', khoang=[MT])), None, lambda d: gan(moc(d), [(0, 1200)]) and gan(lentruoc(d), [(0, 1200)])),
 ('giap + xoay 90', sp(tu(giap='P', xoay=90, goc=[3000, 0, 0], khoang=[MT])), None, None),
]
SAI = [  # nhap sai: phai bao loi hoac canh bao, khong duoc im lang
 ('thieu R', sp({'ten': 'A', 'S': 580, 'C': 2000})), ('tong khoang sai', sp(tu(khoang=[{'r': 500}, {'r': 500}]))),
 ('khoang qua hep', sp(tu(khoang=[{'r': 1140}, {}]))), ('ray la', sp(tu(khoang=[{'hoc': [{'cao': 200, 'ray': 'xyz'}]}]))),
 ('hoc thieu cao', sp(tu(khoang=[{'hoc': [{}]}]))), ('hoc cao qua thung', sp(tu(C=900, khoang=[{'hoc': [{'cao': 400}] * 3}]))),
 ('dot cao hon noc', sp(tu(khoang=[{'dot': [2100]}]))), ('dot co dinh cham noc', sp(tu(khoang=[{'dot_cd': [1890]}]))),
 ('giap la', sp(tu(giap='X'))), ('moc tay + canh lot long', sp(tu(lot=True, khoang=[MT]))), ('dau_lo la', sp(tu(kieu='bep_duoi', dau_lo='X', khoang=[{}]))), ('kieu tu la', sp(tu(kieu='tu_goc'))), ('noc la', sp(tu(noc='kinh'))), ('sai ten khoa khoang', sp(tu(khoan=[{'canh': 2}]))), ('sai ten khoa trong khoang', sp(tu(khoang=[{'cánh': 2}]))),
 ('2 tu trung ten', sp(tu(), tu(goc=[2000, 0, 0]))), ('canh rong', sp(tu(khoang=[{'canh': 1}]))),
 ('thung hoc qua thap', sp(tu(khoang=[{'thung_hoc': {'cao': 200, 'tang': 2}}]))), ('tu am', sp(tu(C=-5))),
 ('thung hoc cao hon thung', sp(tu(C=700, khoang=[{'canh': 2, 'thung_hoc': {'cao': 900, 'tang': 3}}]))),
 ('hong cao qua kho van', sp(tu(C=2600))), ('hau rong khong vach', sp(tu(R=1500))),
]
def main():
    hong = []
    if '--nguon' in sys.argv: H.nap()
    print('Ban dang chay:', rb('HP::NoiThat.method(:dung).source_location[0]')[1])
    if rb('Sketchup.active_model.entities.length')[1]: sys.exit('Mo hinh khong trong - khong chay de tranh xoa nham')
    for ten, s, bao, dk in DUNG:
        ok, r = rb('HP::NoiThat.dung(JSON.parse(%s))' % q(s)); l = []
        if not ok: l.append('KHONG DUNG DUOC: ' + r[:200])
        else:
            if r['canh_bao']: l.append(('canh bao', r['canh_bao'][:3]))
            k = rb('HP::NoiThat.kiem')[1]; l += [(a, len(v), v[:3]) for a, v in k.items() if isinstance(v, list) and v]
            m = rb(MONG); d = rb(DO)[1]
            if bao:
                b = [round(max(x['b'][i] for x in d) - min(x['a'][i] for x in d), 1) for i in range(3)]
                if any(abs(x - y) > .15 for x, y in zip(b, bao)): l.append(('bao', b, 'cho', bao))
            h = rb(KHOET)
            if not h[0] or h[1]['so_loi'] or h[1]['co_mong'] or h[1]['di_qua'] != h[1]['so_khoet']: l.append(('khoet', h[1]))
            if any(x['cocB'] for x in d): l.append('coc ban le nam mat ngoai')
            try:
                if dk and not dk(d): l.append(('sai dieu kien', sorted(x['vt'] for x in d)))
            except Exception as e: l.append(('loi dieu kien', repr(e)))
            if not m[0] or m[1]['so_loi'] or m[1]['hoc_thua'] or (ten != 'xoay 45' and m[1]['lech_kich_thuoc_max'] > .05): l.append(('mong', m[1]))
        print('DAT ' if not l else 'HONG', ten, *l); hong += [ten] if l else []
        n = rb(XOA)[1]
        if n: print('  !! xoa con', n)
    print('--- nhap sai')
    for ten, s in SAI:
        ok, r = rb('HP::NoiThat.dung(JSON.parse(%s))' % q(s)); sot = rb('Sketchup.active_model.entities.length')[1]
        if ok:
            k = rb('HP::NoiThat.kiem')[1]; bat = [a for a, v in k.items() if isinstance(v, list) and v]
            t = ('CANH BAO', r['canh_bao'][:2]) if r['canh_bao'] else (('kiem bat duoc', bat) if bat else ('!! IM LANG', r['so_tam']))
        else: t = ('BAO LOI', r.split('\n')[0][:110], '!! sot %d doi tuong' % sot if sot else '')
        if '!!' in str(t): hong.append(ten)
        print(ten, '->', *t); rb(XOA)
    print('\nKET QUA:', 'DAT HET' if not hong else 'HONG %d: %s' % (len(hong), hong))
main()
