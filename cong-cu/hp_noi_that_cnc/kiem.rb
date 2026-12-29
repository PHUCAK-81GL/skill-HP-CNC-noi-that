# HP NOI THAT CNC - kiem mo hinh: chong nhau, qua kho van, tam bi sua tay, va cham khi mo canh
module HP
  module NoiThat
    class << self
      def hop(e, tr)
        a = e.get_attribute('HP_CAT', 'than'); p = [0, 3].product([1, 4], [2, 5]).map { |i, j, k| (tr * Geom::Point3d.new(a[i].mm, a[j].mm, a[k].mm)).to_a.map { |v| v.to_f * 25.4 } }
        [(0..2).map { |i| p.map { |q| q[i] }.min }, (0..2).map { |i| p.map { |q| q[i] }.max }]
      end

      def kiem
        ds = cac_tam.map { |e, tr| b = hop(e, tr); [e, tr, b[0], b[1], e.get_attribute('HP_CAT', 'vt').to_s] }
        chong = []; qua = []; sua = []; mo = []
        kho = tc['van']['kho'].map { |v| v - 2 * tc['nesting']['le'] }.sort
        ds.each_with_index do |a, i|
          j = JSON.parse(a[0].get_attribute('HP_CAT', 'du_lieu'))
          qua << "#{a[0].name}: #{j['cat'].join('x')}" if j['cat'].min > kho[0] || j['cat'].max > kho[1] || (j['khoa_van'] && j['cat'][0] > kho[1]) || (j['khoa_van'] && j['cat'][1] > kho[0])
          g = Geom::BoundingBox.new; a[0].definition.entities.grep(Sketchup::Edge).each { |x| g.add(x.start.position, x.end.position) }
          tl = [X_AXIS, Y_AXIS, Z_AXIS].map { |v| (ORIGIN.transform(a[1]).distance(Geom::Point3d.new(*v.to_a.map { |q| q * 1000.mm }).transform(a[1]))).to_f / 1000.mm.to_f }
          kt = [g.width, g.height].map { |v| v.to_f * 25.4 }
          sua << a[0].name if (kt[0] - j['ht'][0]).abs > 0.3 || (kt[1] - j['ht'][1]).abs > 0.3 || tl.any? { |v| (v - 1).abs > 1e-3 }
          cho = a[0].get_attribute('HP_CAT', 'cho')
          sua << "#{a[0].name} (bi di chuyen/xoay)" if cho && sua.last != a[0].name && a[0].transformation.to_a.each_with_index.any? { |v, q| (v - cho[q]).abs > (q < 12 ? 1e-3 : 0.1.mm) }
          ds[(i + 1)..-1].each do |b|
            k = (0..2).map { |q| [a[3][q], b[3][q]].min - [a[2][q], b[2][q]].max }
            next if k.min <= 0.5
            # tu xoay goc le: do lai theo truc cua chinh tung tam (hop bao theo truc the gioi bi phinh)
            k = [[a, b], [b, a]].map { |p, q| i2 = p[1].inverse; h1 = hop(p[0], i2 * p[1]); h2 = hop(q[0], i2 * q[1]); (0..2).map { |z| [h1[1][z], h2[1][z]].min - [h1[0][z], h2[0][z]].max } }.min_by(&:min)
            next if k.min <= 0.5
            next if lot_khoet?(a, b) || lot_khoet?(b, a)   # thanh nam gon trong cho khoet cua tam kia
            am = [a[4], b[4]].any? { |v| v == 'HẬU' || v =~ /^HỘC T?\d+ ĐÁY/ } && k.min <= 10.1 && a[4] != b[4]
            chong << "#{a[0].name} x #{b[0].name}: #{k.map { |v| v.round(1) }}" unless am
          end
        end
        ds.each { |a| mo.concat(va_mo(a, ds)) if a[0].get_attribute('HP_CAT', 'ben') && a[0].get_attribute('HP_CAT', 'ban_le') }
        { :so_tam => ds.size, :chong => chong, :qua_kho => qua, :sua_tay => sua, :va_mo_canh => mo }
      end

      # Phan giao cua b voi tam a co nam gon trong 1 cho khoet cua a khong?
      def lot_khoet?(a, b)
        ds = a[0].get_attribute('HP_CAT', 'khoet') || (return false)
        i = a[1].inverse; h = hop(b[0], i * b[1]); th = a[0].get_attribute('HP_CAT', 'than')
        lo = (0..1).map { |q| [h[0][q], th[q]].max }; hi = (0..1).map { |q| [h[1][q], th[q + 3]].min }
        ds.to_a.each_slice(4).any? { |x0, x1, y0, y1| lo[0] > x0 - 0.3 && hi[0] < x1 + 0.3 && lo[1] > y0 - 0.3 && hi[1] < y1 + 0.3 }
      end

      # Canh mo 90 do quanh mep ban le: vat nao nam trong cung quet phia truoc?
      def va_mo(a, ds)
        inv = a[1].inverse; than = a[0].get_attribute('HP_CAT', 'than'); w = than[4]; ra = []
        # he tam canh: x = cao, y = ngang, z = day (z=0 la mat ngoai, z<0 la phia truoc)
        yh = (a[0].get_attribute('HP_CAT', 'du_lieu') && JSON.parse(a[0].get_attribute('HP_CAT', 'du_lieu'))['ct'].find { |c| c['lop'] == tc['layer']['coc'] })
        y0 = yh['tron'][1] < w / 2 ? 0.0 : w; h = y0.zero? ? 1 : -1
        ds.each do |b|
          next if b[0] == a[0]
          x = hop(b[0], inv * b[1])
          next if x[0][0] > than[3] - 1 || x[1][0] < 1 || x[0][2] > -1
          l = (h > 0 ? x[0][1] - y0 : y0 - x[1][1]); u = (h > 0 ? x[1][1] - y0 : y0 - x[0][1])
          next if u < 0.5
          dz = [-x[1][2], 0].max; dy = [l, 0].max
          ra << "#{a[0].name} mo cham #{b[0].name}" if Math.sqrt(dy * dy + dz * dz) < w - 1
        end
        ra
      end
    end
  end
end
