"""Dong goi plugin -> HP_NoiThatCNC.rbz (cai bang Extension Manager > Install Extension). Ngay viet 2026-12-27"""
import zipfile, glob, os
os.chdir(os.path.dirname(os.path.abspath(__file__)))
with zipfile.ZipFile('HP_NoiThatCNC.rbz', 'w', zipfile.ZIP_DEFLATED) as z:
    for f in ['hp_noi_that_cnc.rb'] + sorted(glob.glob('hp_noi_that_cnc/*')): z.write(f, f.replace('\\', '/')); print(f)
