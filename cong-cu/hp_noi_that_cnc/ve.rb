# HP NOI THAT CNC - phan ve: Tam -> group SketchUp (tag + thuoc tinh ABF de ABF nhan duoc) va xuat TAM.JSON
module HP
  module NoiThat
    class << self
      def dung_file(f); dung(JSON.parse(File.read(f, :encoding => 'bom|UTF-8'))); end

      # Dung toan bo SPEC. Gom 1 lan Undo.
      def dung(spec, op = true)
        c = Tinh.new(spec).chay; m = Sketchup.active_model
        m.start_operation('HP dung tu', true) if op
        dem = m.get_attribute('HP_CNC', 'dem', 0).to_i
        c.tams.group_by { |t| t.them['tu'] }.each do |ten, ds|
          u = spec['tu'].find { |q| q['ten'] == ten }; o = (u['goc'] || [0, 0, 0])
          g = m.entities.add_group; g.name = ten
          ds.each { |t| t.id = (dem += 1); ve_tam(g.entities, t, o, spec) }
          tr = Geom::Transformation.translation(Geom::Vector3d.new(*o.map { |v| v.to_f.mm }))
          tr *= Geom::Transformation.rotation(ORIGIN, Z_AXIS, u['xoay'].to_f.degrees) if u['xoay']
          g.transformation = tr
          g.set_attribute('HP_CNC', 'spec', JSON.generate(u))
        end
        m.set_attribute('HP_CNC', 'dem', dem)
        m.set_attribute('HP_CNC', 'du_an', spec['du_an'].to_s)
        m.commit_operation if op
        { :so_tam => c.tams.size, :canh_bao => c.canh_bao }
      rescue StandardError
        m.abort_operation if op && m
        raise
      end

      def tag(n); m = Sketchup.active_model; n == 'Layer0' ? m.layers[0] : (m.layers[n] || m.layers.add(n)); end

      def vat_lieu(n, spec)
        ms = Sketchup.active_model.materials
        return ms[n] if ms[n]
        x = ms.add(n); f = (spec['anh_vl'] || {})[n] || File.join(File.expand_path(tc['kho_vat_lieu'].to_s, DIR), n.strip + '.jpg')
        if f && File.exist?(f)
          x.texture = f
          x.texture.size = x.texture.image_width > x.texture.image_height ? [2400.mm, 1200.mm] : [1200.mm, 2400.mm]   # anh ngang: van chay theo be ngang anh
        else
          h = n.each_byte.inject(7) { |a, b| (a * 31 + b) % 9973 }
          x.color = Sketchup::Color.new(170 + h % 70, 140 + (h / 7) % 80, 100 + (h / 49) % 90)
        end
        x
      end

      # Cho khoet ho mep truoc trong he toa do tam: [x0, x1, sau, canh D|T]
      def khoet_tam(t)
        t.khoet.map do |z0, z1, s|
          raise "Tam #{t.ten}: khoet chi lam cho tam dung" unless t.g == 2 && t.b == 1
          a = [z0, t.mn[2]].max - t.mn[2]; z = [z1, t.mx[2]].min - t.mn[2]
          raise "Tam #{t.ten}: khoet ngoai tam" if z - a < 1
          [a, z, s, t.sy < 0 ? 'T' : 'D']
        end
      end

      # Bien 2D cua tam trong he toa do tam, co mong va khoet goc dao r
      def bien(t)
        mm = tc['mong']; md = mm['dai'].to_f; r = mm['r_dao'].to_f; l = t.dai; w = t.rong
        canh = { 'D' => [], 'R' => [], 'T' => [], 'L' => [] }
        t.mong.each do |q|
          p = t.mn.dup; lc = 3 - q[:truc] - t.a; p[lc] = q[:tam]; loc = t.lc(p)
          if q[:truc] == t.g then canh[q[:dau] > 0 ? 'R' : 'L'] << [loc[1], q[:rong]]
          else canh[q[:dau] * t.sy > 0 ? 'T' : 'D'] << [loc[0], q[:rong]] end
        end
        f = { 'D' => lambda { |s, o| [s, -o] }, 'R' => lambda { |s, o| [l + o, s] }, 'T' => lambda { |s, o| [l - s, w + o] }, 'L' => lambda { |s, o| [-o, w - s] } }
        kho = khoet_tam(t); kc = { 'D' => [], 'T' => [] }
        kho.each { |a, z, d, k| kc[k] << (k == 'D' ? [a, z, d] : [l - z, l - a, d]) }
        dau = lambda { |k| (kc[k] || []).find { |q| q[0] < 0.01 } }; cuoi = lambda { |k| (kc[k] || []).find { |q| q[1] > l - 0.01 } }
        truoc = { 'D' => 'L', 'R' => 'D', 'T' => 'R', 'L' => 'T' }
        pts = []
        { 'D' => l, 'R' => w, 'T' => l, 'L' => w }.each do |k, dai|
          pts << f[k][0, 0] unless dau[k] || cuoi[truoc[k]]   # goc bi khoet thi bo dinh goc
          (kc[k] || []).sort.each do |a, z, dk|
            pts << f[k][a, 0] if a > 0.01
            pts << f[k][a, -dk] << f[k][z, -dk]
            pts << f[k][z, 0] if z < dai - 0.01
          end
          canh[k].map { |c, b| [%w[T L].include?(k) ? dai - c : c, b] }.sort.each do |c, b|
            a = c - b / 2; z = c + b / 2; h = r * 0.866; g = r * 0.5
            [[a, 0], [a + g, r - h], [a + h, r - g], [a + r, r], [a + h, r + g], [a + g, r + h], [a, 2 * r], [a, md],
             [z, md], [z, 2 * r], [z - g, r + h], [z - h, r + g], [z - r, r], [z - h, r - g], [z - g, r - h], [z, 0]].each { |s, o| pts << f[k][s, o] }
          end
        end
        pts
      end

      # Chi tiet gia cong -> hinh 2D trong he toa do tam. [lop, mat, sau, kieu, du lieu, kem]
      def chi_tiet(t)
        r = tc['mong']['r_dao'].to_f
        t.ct.map do |c|
          mat = c[:phia] == t.mat ? 'A' : 'B'; e = { :lop => c[:lop], :mat => mat, :sau => c[:sau].round(2), :loai => c[:loai], :ten => c[:ten] }
          case c[:loai]
          when 'mong'
            p = t.lc(c[:tam]); a = c[:rong] / 2; b = c[:day] / 2; q = []
            [[1, 1, 90, -90], [1, -1, 90, -90], [-1, -1, 270, 90], [-1, 1, 270, 90]].each do |sx, sy, g0, g1|
              (0..4).each { |i| g = (g0 + (g1 - g0) * i / 4.0) * Math::PI / 180; q << [sx * a + r * Math.cos(g), sy * (b - r) + r * Math.sin(g)] }
            end
            q = q.map { |x, y| [y, x] } unless c[:doc] == t.g
            e[:pts] = q.map { |x, y| [p[0] + x, p[1] + y] }
          when 'ranh'
            a = t.lc(c[:mn]); b = t.lc(c[:mx]); x = [a[0], b[0]].sort; y = [a[1], b[1]].sort
            e[:pts] = [[x[0], y[0]], [x[1], y[0]], [x[1], y[1]], [x[0], y[1]]]
          else
            p = t.lc(c[:tam]); e[:tron] = [p[0], p[1], c[:d] / 2.0]
          end
          e
        end
      end

      def ve_tam(ents, t, o, spec)
        g = ents.add_group; g.name = "__#{t.id}. #{t.ten}"; e = g.entities; d = t.day
        pts = bien(t); fc = e.add_face(pts.map { |x, y| Geom::Point3d.new(x.mm, y.mm, 0) })
        fc.reverse! if fc.normal.z < 0
        fc.pushpull(d.mm)
        vl = vat_lieu(t.vl, spec)
        g.material = vl
        cd = t.canh_dan; ab = tc['dan_canh']; lim = t.bien_cat
        e.grep(Sketchup::Face).each do |f|
          n = f.normal
          if n.z.abs > 0.99
            f.set_attribute('ABF', 'is-labeled-face', true) if n.z > 0
            if vl.texture
              z = n.z > 0 ? d.mm : 0
              ngang = vl.texture.image_width > vl.texture.image_height; a1 = ngang ? [0, 1, 1] : [1, 0, 1]; a2 = ngang ? [1, 0, 1] : [0, 1, 1]
              f.position_material(vl, [Geom::Point3d.new(0, 0, z), [0, 0, 1], Geom::Point3d.new(0, 1200.mm, z), a1, Geom::Point3d.new(2400.mm, 0, z), a2], true)
            end
          else
            k = if n.x > 0.99 then 'R' elsif n.x < -0.99 then 'L' elsif n.y > 0.99 then 'T' elsif n.y < -0.99 then 'D' end
            yf = f.vertices[0].position.y.to_f; day_khoet = { 'D' => yf, 'T' => t.rong.mm - yf }[k].to_f > 0.5.mm   # day cho khoet khong dan chi
            f.set_attribute('ABF', 'edge-band-id', 0) if k && cd.include?(k) && !day_khoet
          end
        end
        ct = chi_tiet(t)
        ct.each do |c|
          s = e.add_group; s.name = c[:lop]; s.layer = tag(c[:lop]); z = c[:mat] == 'A' ? d.mm : 0
          if c[:pts]
            s.entities.add_face(c[:pts].map { |x, y| Geom::Point3d.new(x.mm, y.mm, z) })
            s.set_attribute('ABF', 'is-intersect', true)
          else
            s.entities.add_circle(Geom::Point3d.new(c[:tron][0].mm, c[:tron][1].mm, z), Z_AXIS, c[:tron][2].mm, 24)
            s.set_attribute('ABF', 'is-hinge-part-b', true) if c[:ten]
            s.set_attribute('ABF', 'setting-name', c[:ten]) if c[:ten]
          end
          s.entities.each { |x| x.layer = tag(c[:lop]) if x.is_a?(Sketchup::Edge) }
          s.set_attribute('ABF', 'is-user-nesting-obj', true)
          s.set_attribute('HP_CAT', 'sau', c[:sau]); s.set_attribute('HP_CAT', 'mat', c[:mat])
        end
        if t.them['mo']
          s = e.add_group; s.name = 'HUONG MO'; s.layer = tag(tc['layer']['huong_mo'])
          q = t.them['mo'].map { |p| l = t.lc(p); Geom::Point3d.new(l[0].mm, l[1].mm, 0) }
          s.entities.add_line(q[0], q[1]); s.entities.add_line(q[1], q[2])
        end
        g.layer = tag(t.tag)
        g.set_attribute('ABF', 'is-board', true); g.set_attribute('ABF', 'board-index', t.id); g.set_attribute('ABF', 'label-rotation', 0)
        g.set_attribute('ABF', 'edge-band-types', [0, ab['ten'], ab['day'].to_f, ab['mau'], 0]) unless cd.empty?
        # vi tri: truc x -> van go, z -> mat gia cong
        ax = lambda { |i, s| v = [0, 0, 0]; v[i] = s; Geom::Vector3d.new(*v) }
        go = t.mn.dup; go[t.b] = t.mx[t.b] if t.sy < 0; go[t.a] = t.mx[t.a] if t.mat < 0
        go = go.each_with_index.map { |v, i| (v - o[i].to_f).mm }
        g.transformation = Geom::Transformation.axes(Geom::Point3d.new(*go), ax[t.g, 1], ax[t.b, t.sy], ax[t.a, t.mat])
        g.set_attribute('HP_CAT', 'cho', g.transformation.to_a.map(&:to_f))   # vi tri goc trong thung, de biet tam bi keo di
        g.set_attribute('HP_CAT', 'vt', t.vt); g.set_attribute('HP_CAT', 'tu', t.them['tu'])
        g.set_attribute('HP_CAT', 'than', [0.0, 0.0, 0.0, t.dai, t.rong, d])
        g.set_attribute('HP_CAT', 'khoet', khoet_tam(t).flat_map { |a, z, s, k| k == 'D' ? [a, z, 0.0, s] : [a, z, t.rong - s, t.rong] }) unless t.khoet.empty?
        %w[ben ban_le ray].each { |k| g.set_attribute('HP_CAT', k, t.them[k]) if t.them[k] }
        g.set_attribute('HP_CAT', 'du_lieu', JSON.generate(ban_ghi(t, pts, ct, cd, lim, spec)))
        g
      end

      # Ban ghi TAM.JSON: da tru chi, goc (0,0), x = chieu van
      def ban_ghi(t, pts, ct, cd, lim, spec)
        n = tc['dan_canh']['day'].to_f; x0, x1, y0, y1 = lim
        cx0 = x0 + (cd.include?('L') ? n : 0); cx1 = x1 - (cd.include?('R') ? n : 0)
        cy0 = y0 + (cd.include?('D') ? n : 0); cy1 = y1 - (cd.include?('T') ? n : 0)
        r = lambda { |v| v.round(2) }
        q = pts.map { |x, y| [r[[[x, cx0].max, cx1].min - cx0], r[[[y, cy0].max, cy1].min - cy0]] }
        q = q.each_with_index.reject { |p, i| p == q[i - 1] }.map(&:first)
        { 'id' => t.id, 'ten' => t.ten, 'vt' => t.vt, 'vl' => t.vl, 'day' => r[t.day], 'ht' => [r[x1 - x0], r[y1 - y0]], 'cat' => [r[cx1 - cx0], r[cy1 - cy0]],
          'khoa_van' => !(spec['van_tron'] || []).include?(t.vl), 'dan' => cd, 'bien' => q,
          'ct' => ct.map { |c|
            h = { 'lop' => c[:lop], 'mat' => c[:mat], 'sau' => c[:sau] }
            c[:pts] ? h.merge('kin' => true, 'pts' => c[:pts].map { |x, y| [r[x - cx0], r[y - cy0]] }) : h.merge('tron' => [r[c[:tron][0] - cx0], r[c[:tron][1] - cy0], r[c[:tron][2]]])
          } }.merge(t.them['ray'] ? { 'ray' => t.them['ray'] } : {}).merge(t.them['so_ban_le'] ? { 'ban_le' => [t.them['ban_le'], t.them['so_ban_le']] } : {})
      end

      # Duyet moi tam HP trong mo hinh: tra [instance, transformation tuyet doi]
      def cac_tam(es = Sketchup.active_model.entities, tr = Geom::Transformation.new, ra = [])
        es.each do |e|
          next unless e.is_a?(Sketchup::Group) || e.is_a?(Sketchup::ComponentInstance)
          if e.get_attribute('HP_CAT', 'du_lieu') then ra << [e, tr * e.transformation]
          else cac_tam(e.definition.entities, tr * e.transformation, ra) end
        end
        ra
      end

      def xuat_tam(f)
        ds = cac_tam.map { |e, _| JSON.parse(e.get_attribute('HP_CAT', 'du_lieu')) }
        # tam chep tay trung ma -> cap ma moi
        co = {}; mx = ds.map { |t| t['id'] }.max.to_i
        ds.each { |t| t['id'] = (mx += 1) if co[t['id']]; co[t['id']] = true }
        File.open(f, 'w:UTF-8') { |h| h.write(JSON.generate('du_an' => Sketchup.active_model.get_attribute('HP_CNC', 'du_an', ''), 'tam' => ds)) }
        ds.size
      end

      def an_canh
        l = Sketchup.active_model.layers['Cánh']; l.visible = !l.visible? if l
      end
    end
  end
end
