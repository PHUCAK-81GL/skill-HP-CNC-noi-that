"""Dung ca 25 mau vao mot mo hinh trong SketchUp roi kiem. Them --skp FILE.skp de luu thanh file thu vien.
   python kiem_25_mau.py [-f] [--skp "THU VIEN MAU.skp"]      (-f: bo mo hinh dang mo chua luu)"""
import sys,json,glob,os
G=os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0,G)
import hpnt as H; H.nap()
if H.rb('Sketchup.active_model.modified?') and '-f' not in sys.argv: sys.exit('Mo hinh dang mo chua luu - luu truoc, hoac them -f de bo')
H.rb('Sketchup.active_model.close(true); m=Sketchup.active_model; m.entities.clear!; m.definitions.purge_unused; m.materials.purge_unused; 1')
mong=open(G+'/kiem_mong.rb',encoding='utf-8').read()
x=y=0; ok=0
for f in sorted(glob.glob(G+'/../thu-vien/mau/*.json')):
    J=json.load(open(f,encoding='utf-8')); n=os.path.basename(f)[:-5]
    w=max(u.get('goc',[0,0,0])[0]+u['R'] for u in J['tu'])
    if x+w>14000: x=0;y+=3500
    for u in J['tu']:
        g=u.get('goc',[0,0,0]); u['goc']=[g[0]+x,g[1]+y,g[2]]; u['ten']=n+'|'+u['ten']
    try:
        r=H.rb('HP::NoiThat.dung(JSON.parse(%s))'%json.dumps(json.dumps(J,ensure_ascii=False),ensure_ascii=False).replace('#','\\#')); ok+=1
        print('OK ',n,r['so_tam'],r['canh_bao'][:4])
    except SystemExit as e: print('LOI',n,str(e).split('\n')[0])
    x+=w+900
r=H.rb('HP::NoiThat.kiem'); print(ok,{k:(v if isinstance(v,int) else (len(v),v[:12])) for k,v in r.items()}); print(H.rb(mong)); print(H.rb(open(G+'/kiem_khoet.rb',encoding='utf-8').read()))
if '--skp' in sys.argv:
    f=os.path.abspath(sys.argv[sys.argv.index('--skp')+1]).replace('\\','/')
    if os.path.exists(f): sys.exit('Da co file, khong ghi de: '+f)
    print('Luu skp:',H.rb('Sketchup.active_model.save(%s)'%json.dumps(f,ensure_ascii=False)))
