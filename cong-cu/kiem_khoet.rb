# Kiem doc lap tren hinh that: thanh moc tay / len chan di qua hong, xan, vach nao thi mat van tam do phai trong dung cho (khit 4 phia), va thanh khong co mong
ds=HP::NoiThat.cac_tam; loi=[]; qua=0; co_mong=[]
tr0=ds.select{|e,_| e.get_attribute('HP_CAT','vt').to_s =~ /MÓC TAY|LEN CHÂN|ĐỠ ĐÁY/}
dung=ds.select{|e,_| e.get_attribute('HP_CAT','vt').to_s =~ /HÔNG|XẮN|VÁCH/}
co_mong=tr0.select{|e,_| f=e.definition.entities.grep(Sketchup::Edge).flat_map{|x| [x.start.position,x.end.position]}.map{|p| [p.x,p.y,p.z].map{|v| v.to_f.round(3)}}.uniq; f.size!=8}.map{|e,_| e.name}
tr0.each{|e,t| dung.each{|g,u| i=u.inverse; h=HP::NoiThat.hop(e,i*t); a=g.get_attribute('HP_CAT','than')
  lo=(0..2).map{|q| [h[0][q],a[q]].max}; hi=(0..2).map{|q| [h[1][q],a[q+3]].min}; next if (0..2).any?{|q| hi[q]-lo[q]<0.5}
  qua+=1; f=g.definition.entities.grep(Sketchup::Face).select{|x| x.normal.z.abs>0.99}.max_by(&:area); z=f.vertices[0].position.z.to_f*25.4
  o=lambda{|x,y| c=f.classify_point(Geom::Point3d.new(x.mm,y.mm,z.mm)); c==Sketchup::Face::PointInside}
  [0.02,0.5,0.98].product([0.02,0.5,0.98]).each{|r,s| x=lo[0]+(hi[0]-lo[0])*r; y=lo[1]+(hi[1]-lo[1])*s; loi<<[e.name,g.name,'chua khoet',x.round,y.round] if o[x,y]}
  mx=(lo[0]+hi[0])/2; my=(lo[1]+hi[1])/2
  [[lo[0]-0.5,my],[hi[0]+0.5,my],[mx,lo[1]-0.5],[mx,hi[1]+0.5]].each{|x,y| next if x<a[0]||x>a[3]||y<a[1]||y>a[4]; loi<<[e.name,g.name,'khoet rong hon thanh',x.round(1),y.round(1)] unless o[x,y]}}}
{:di_qua=>qua,:so_khoet=>dung.map{|g,_| (g.get_attribute('HP_CAT','khoet')||[]).to_a.size/4}.inject(0,:+),:loi=>loi.first(8),:so_loi=>loi.size,:co_mong=>co_mong}
