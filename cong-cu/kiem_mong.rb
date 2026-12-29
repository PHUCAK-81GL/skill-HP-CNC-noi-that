# Kiem doc lap: moi dau mong duong (tu hinh that) phai nam trong 1 hoc am, sau 13
ds=HP::NoiThat.cac_tam; hoc=[]; loi=[]; n=0; km=0
mm=lambda{|p| p.to_a.map{|v| v.to_f*25.4}}
ds.each{|e,tr| e.definition.entities.grep(Sketchup::Group).each{|g| next unless g.layer.name=='ABF_DOGBONE'; bb=Geom::BoundingBox.new; g.entities.grep(Sketchup::Edge).each{|x| bb.add(tr*g.transformation*x.start.position)}; hoc<<[mm[bb.min],mm[bb.max],e.name,false]}}
ds.each{|e,tr| a=e.get_attribute('HP_CAT','than'); d=a[5]
 e.definition.entities.grep(Sketchup::Edge).each{|x| p=mm[x.start.position];q=mm[x.end.position]; next unless p[2].abs<0.01&&q[2].abs<0.01
  k=(0..1).find{|i| (p[i]-q[i]).abs<0.01 && (p[i]<a[i]-12.9||p[i]>a[i+3]+12.9)}; next unless k; l=(p[1-k]-q[1-k]).abs; next if l<20
  n+=1; s=p[k]<0 ? 13:-13
  c=[0,0,d/2]; c[k]=p[k]+s; c[1-k]=(p[1-k]+q[1-k])/2; w=mm[tr*Geom::Point3d.new(*c.map{|v|v.mm})]
  h=hoc.find{|b| (0..2).all?{|i| w[i]>b[0][i]-0.05&&w[i]<b[1][i]+0.05} && (0..2).all?{|i| (b[1][i]-b[0][i])<0.1 || ((b[0][i]+b[1][i])/2-w[i]).abs<0.1}}
  if h then km=[km,((h[1][0]-h[0][0])+(h[1][1]-h[0][1])+(h[1][2]-h[0][2])-l-7-d-0.2).abs].max; h[3]=true else loi<<[e.name,l.round,w.map{|v|v.round(1)}] end}}
{mong:n,hoc:hoc.size,mong_khong_co_hoc:loi.first(8),so_loi:loi.size,hoc_thua:hoc.count{|h|!h[3]},lech_kich_thuoc_max:km.round(2)}
