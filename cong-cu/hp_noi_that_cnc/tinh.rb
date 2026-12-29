# HP NOI THAT CNC - phan tinh: SPEC -> danh sach tam (chua ve). Toa do mm, goc truoc-trai-duoi.
require 'json'
module HP
  module NoiThat
    DIR = File.dirname(__FILE__).dup.force_encoding('UTF-8') unless defined?(DIR)
    def self.tc
      @tc ||= JSON.parse(File.read(File.join(DIR, 'tieu_chuan.json'), :encoding => 'UTF-8'))
    end

    # Mot tam van: khoi hop truc thang + mong duong + chi tiet gia cong (toa do tu)
    class Tam
      attr_accessor :ten, :vt, :vl, :mn, :mx, :a, :g, :mat, :dan, :mong, :ct, :tag, :id, :them, :khoet
      # a: truc chieu day (0/1/2), g: truc van go, mat: +1/-1 huong mat gia cong A theo truc a
      def initialize(ten, vt, vl, mn, mx, g, mat, dan)
        @ten, @vt, @vl, @g, @mat, @dan = ten, vt, vl, g, mat, dan
        @mn = mn.map(&:to_f); @mx = mx.map(&:to_f)
        d = (0..2).map { |i| @mx[i] - @mn[i] }
        raise "Tam #{ten}: kich thuoc am/bang 0 #{d.map { |v| v.round(1) }}" if d.min <= 0.01
        @a = d.index(d.min); @mong = []; @ct = []; @khoet = []; @tag = 'Layer0'; @them = {}
        raise "Tam #{ten}: truc van trung truc day" if @a == @g
      end
      def day; @mx[@a] - @mn[@a]; end
      def b; 3 - @a - @g; end
      # Dau cua truc ly trong he toa do tay phai: lx=+g, lz=mat*a, ly = lz x lx
      def sy
        e = lambda { |i| [0, 1, 2].map { |k| k == i ? 1 : 0 } }
        z = e[@a].map { |v| v * @mat }; x = e[@g]
        y = [z[1] * x[2] - z[2] * x[1], z[2] * x[0] - z[0] * x[2], z[0] * x[1] - z[1] * x[0]]
        y[b]
      end
      # toa do tu -> toa do tam (x doc van, y ngang, z day; mat A o z=day)
      def lc(p)
        [p[@g] - @mn[@g], sy > 0 ? p[b] - @mn[b] : @mx[b] - p[b], @mat > 0 ? p[@a] - @mn[@a] : @mx[@a] - p[@a]]
      end
      def dai; @mx[@g] - @mn[@g]; end
      def rong; @mx[b] - @mn[b]; end
      # canh dan -> D,T,L,R
      def canh_dan
        @dan.map do |ax, s|
          if ax == @g then s > 0 ? 'R' : 'L'
          elsif ax == b then (s * sy) > 0 ? 'T' : 'D' end
        end.compact.uniq
      end
      # Mot dau canh co mong nho ra -> khong dan chi canh do
      def bo_dan_co_mong!
        c = @mong.map { |m| [m[:truc], m[:dau]] }.uniq
        @dan.reject! { |x| c.include?(x) }
      end
      def bien_cat
        # khung bao gom ca mong (kich thuoc 3D)
        l = [0.0, dai, 0.0, rong]; md = NoiThat.tc['mong']['dai']
        @mong.each do |m|
          if m[:truc] == @g then m[:dau] > 0 ? l[1] = dai + md : l[0] = -md
          else (m[:dau] * sy) > 0 ? l[3] = rong + md : l[2] = -md end
        end
        l
      end
    end

    class Tinh
      attr_reader :tams, :canh_bao
      def initialize(spec)
        @s = spec; @tams = []; @canh_bao = []; @c = NoiThat.tc
        @t = (spec['t'] || @c['van']['day_than']).to_f
        @th = (spec['hau'] || @c['van']['day_hau']).to_f
        @tcanh = (spec['t_canh'] || @t).to_f
        @vl = { 'than' => 'THAN', 'canh' => 'CANH' }.merge(spec['vl'] || {})
        @vl['hau'] ||= @vl['than']; @vl['chan'] ||= @vl['than']; @vl['hoc'] ||= @vl['than']
      end

      def chay
        soat_spec
        xep_len
        @s['tu'].each { |u| mot_tu(u) }
        @tams.each(&:bo_dan_co_mong!)
        @tams.each_with_index { |t, i| t.id = i + 1 }
        self
      end

      private

      # Soat SPEC truoc khi dung: khoa la, gia tri la, trung ten -> bao loi ngay, khong dung im lang
      KHOA = {
        'spec' => %w[du_an t hau t_canh vl tu van_tron anh_vl ghi_chu],
        'tu' => %w[ten goc R S C kieu chan do_day noc noc_ha chi_noc ba_cao khung_chan hau khoang canh_chung khe lot ho_dinh xoay xuong_chan dau_lo giap ghi_chu],
        'khoang' => %w[r dot dot_cd hoc canh ban_le moc_tay thung_hoc lui ghi_chu],
        'hoc' => %w[cao ray dai hop], 'thung_hoc' => %w[cao cot tang ray dai hop lui thut]
      }
      def soat_khoa(h, loai, noi)
        raise "#{noi}: phai la {...}" unless h.is_a?(Hash)
        la = h.keys.reject { |k| k.start_with?('_') || KHOA[loai].include?(k) }
        raise "#{noi}: khong hieu khoa #{la.join(', ')} (duoc dung: #{KHOA[loai].join(' ')})" unless la.empty?
      end

      def soat_spec
        soat_khoa(@s, 'spec', 'SPEC')
        raise 'SPEC: thieu danh sach tu' unless @s['tu'].is_a?(Array) && !@s['tu'].empty?
        @s['tu'].each do |u|
          n = u['ten'] || raise('SPEC: co tu thieu ten'); soat_khoa(u, 'tu', n)
          raise "#{n}: kieu '#{u['kieu']}' khong co (dung | bep_duoi | treo)" unless [nil, 'dung', 'bep_duoi', 'treo'].include?(u['kieu'])
          raise "#{n}: noc '#{u['noc']}' khong co (tam | ba)" unless [nil, 'tam', 'ba'].include?(u['noc'])
          raise "#{n}: giap phai la T, P hoac TP" unless [nil, 'T', 'P', 'TP'].include?(u['giap'])
          (u['khoang'] || []).each_with_index do |k, i|
            nk = "#{n} khoang #{i + 1}"; soat_khoa(k, 'khoang', nk)
            raise "#{nk}: canh phai la 0, 1, 2" unless [nil, 0, 1, 2].include?(k['canh'])
            raise "#{n}: dau_lo phai la T, P hoac TP" unless [nil, 'T', 'P', 'TP'].include?(u['dau_lo'])
            raise "#{nk}: ban_le phai la T hoac P" unless [nil, 'T', 'P'].include?(k['ban_le'])
            (k['hoc'] || []).each { |h| soat_khoa(h, 'hoc', "#{nk} hoc") }
            soat_khoa(k['thung_hoc'], 'thung_hoc', "#{nk} thung_hoc") if k['thung_hoc']
          end
        end
        tr = @s['tu'].map { |u| u['ten'] }; tr = tr.select { |q| tr.count(q) > 1 }.uniq
        raise "SPEC: trung ten tu #{tr.join(', ')}" unless tr.empty?
      end

      def them(vt, vl, mn, mx, g, mat, dan, tag = nil)
        o = @o
        t = Tam.new("#{@u['ten']}_#{vt}", vt, vl, (0..2).map { |i| mn[i] + o[i] }, (0..2).map { |i| mx[i] + o[i] }, g, mat, dan)
        t.tag = tag if tag
        t.them['tu'] = @u['ten']
        @tams << t; t
      end

      # Ghep mong: dau tam a (truc tr, phia dau +1/-1) dam vuong goc vao mat tam bb
      def ghep(a, tr, dau, bb)
        m = @c['mong']; ax = a.a; lc = 3 - tr - ax
        raise "Ghep sai truc: #{a.ten} -> #{bb.ten}" unless bb.a == tr
        pf = dau > 0 ? a.mx[tr] : a.mn[tr]
        mb = dau > 0 ? bb.mn[tr] : bb.mx[tr]
        raise "Ghep ho #{(pf - mb).round(2)}: #{a.ten} -> #{bb.ten}" if (pf - mb).abs > 0.05
        lo = [a.mn[lc], bb.mn[lc]].max; hi = [a.mx[lc], bb.mx[lc]].min; l = hi - lo
        return @canh_bao << "#{a.ten} -> #{bb.ten}: canh tiep xuc #{l.round(1)} qua ngan, khong lam mong" if l < 45
        r = m['bang'].find { |q| l >= q[0] }
        if r
          w = r[1].to_f; ins = r[2].to_f
          # Chong dung mong tu mat doi dien cua cung vach -> so le
          tz = (a.mn[ax] + a.mx[ax]) / 2
          lui = 0
          3.times do
            vt = vi_tri(lo + ins + lui, hi - ins - lui, w, m['buoc_max'])
            dung = bb.ct.any? { |c| c[:loai] == 'mong' && c[:phia] != -dau && (c[:tam][ax] - tz).abs < a.day + 6 && vt.any? { |v| (c[:tam][lc] - v).abs < w + 8 } }
            break unless dung
            lui += m['so_le']
          end
          vt = vi_tri(lo + ins + lui, hi - ins - lui, w, m['buoc_max'])
        else
          w = [l - 30, 50].min.to_f; vt = [(lo + hi) / 2.0]
        end
        tz = (a.mn[ax] + a.mx[ax]) / 2.0
        vt.each_with_index do |v, i|
          a.mong << { :truc => tr, :dau => dau, :tam => v, :rong => w }
          p = [0, 0, 0]; p[tr] = mb; p[lc] = v; p[ax] = tz
          bb.ct << { :loai => 'mong', :lop => @c['layer']['mong'], :tam => p, :doc => lc, :rong => w + 2 * m['ho_rong'], :day => a.day + 2 * m['ho_day'], :sau => m['sau_hoc'].to_f, :phia => -dau }
          next unless r && (i == 0 || i == vt.size - 1)
          q = p.dup; q[lc] = v + (i == 0 ? -1 : 1) * (w / 2 + m['km_cach_mep_mong'])
          bb.ct << { :loai => 'lo', :lop => @c['layer']['khoan_moi'], :tam => q, :d => m['km_d'].to_f, :sau => bb.day, :phia => -dau } if q[lc] > lo + 5 && q[lc] < hi - 5
        end
      end

      # Khoet ho mep truoc tam dung (hong, xan, vach) cho thanh moc tay / len chan chay qua, khong mong (do 7 file mau).
      # z0, z1: cao do trong thung; sau = day thanh
      def khoet(tam, z0, z1, sau = @t)
        tam.khoet << [z0 + @o[2], z1 + @o[2], sau.to_f]
      end

      # Hong 'T'/'P' co thung hay nep ap sat khong (che dau thanh o doan cao z0..z1)? Co -> thanh chay ra het mat ngoai hong
      def giap?(u, ben, z0, z1)
        return true if u['giap'].to_s.include?(ben)
        return false if u['xoay']
        o = goc(u); x = ben == 'T' ? o[0] : o[0] + u['R'].to_f
        @s['tu'].any? do |v|
          next if v.equal?(u) || v['xoay']
          q = goc(v); xv = ben == 'T' ? q[0] + v['R'].to_f : q[0]
          day = q[2] + (v['kieu'] == 'bep_duoi' ? (v['chan'] || @c['tu']['chan']).to_f : 0)
          (xv - x).abs < 0.5 && q[1] < o[1] + 0.5 && q[1] + v['S'].to_f > o[1] + @t && day < o[2] + z0 + 0.5 && q[2] + v['C'].to_f > o[2] + z1 - 0.5
        end
      end

      def goc(u); (u['goc'] || [0, 0, 0]).map(&:to_f); end

      # Len chan ngoai cung: cac thung dung ap sat, cung mat truoc, cung chan -> 1 thanh lien, chi noi tai mep thung khi qua kho van
      def xep_len
        @len = {}; max = @c['van']['kho'].max - 2 * @c['nesting']['le']
        co = @s['tu'].select { |u| [nil, 'dung'].include?(u['kieu']) && !u['do_day'] && u['khung_chan'] != false && chan_cua(u) > 0 && u['R'] && u['S'] && u['C'] }
        nhom = []
        co.sort_by { |u| goc(u) }.each do |u|
          o = goc(u)
          g = u['xoay'] ? nil : nhom.find { |n| v = n.last; q = goc(v); !v['xoay'] && (q[0] + v['R'].to_f - o[0]).abs < 0.5 && (q[1] - o[1]).abs < 0.01 && (q[2] - o[2]).abs < 0.01 && chan_cua(v) == chan_cua(u) && o[0] + u['R'].to_f - goc(n[0])[0] <= max }
          g ? g << u : nhom << [u]
        end
        nhom.each do |n|
          a = n.first; b = n.last; x1 = goc(b)[0] - goc(a)[0] + b['R'].to_f
          @len[a['ten']] = [giap?(a, 'T', 0, chan_cua(a)) ? 0.0 : @t, giap?(b, 'P', 0, chan_cua(b)) ? x1 : x1 - @t]
        end
      end

      def chan_cua(u); (u['chan'] || @c['tu']['chan']).to_f; end

      def vi_tri(a, b, w, buoc)
        c1 = a + w / 2; c2 = b - w / 2
        return [(a + b) / 2.0] if c2 - c1 < w + 10
        n = ((c2 - c1) / buoc).ceil
        n = 1 if n < 1
        (0..n).map { |i| c1 + (c2 - c1) * i / n }
      end

      def ranh(tam, lop, mn, mx, phia, sau)
        tam.ct << { :loai => 'ranh', :lop => lop, :mn => mn.each_with_index.map { |v, i| v + @o[i] }, :mx => mx.each_with_index.map { |v, i| v + @o[i] }, :phia => phia, :sau => sau.to_f }
      end

      def mot_tu(u)
        @u = u; @o = (u['goc'] || [0, 0, 0]).map(&:to_f)
        r, s, c = %w[R S C].map { |k| (u[k] || raise("#{u['ten']}: thieu #{k}")).to_f }
        t = @t; kb = u['kieu'] || 'dung'; bep = kb == 'bep_duoi'
        chan = (u['chan'] || (u['do_day'] ? u['do_day'] : (kb == 'treo' ? 0 : @c['tu']['chan']))).to_f
        chan = 0.0 if kb == 'treo'
        ha = (u['noc_ha'] || 0).to_f; cn = c - ha   # noc ha xuong so voi dinh hong (chua cho chi noc)
        noc = u['noc'] || (bep ? 'ba' : 'tam'); ba = (u['ba_cao'] || 70).to_f
        ll = @c['tu']['lui_lung'].to_f; vt = @vl['than']; ye = s - ll
        tr = [[1, -1]]                                        # dan canh truoc
        z0 = bep ? chan + t : 0.0
        ht = them('HÔNG T', vt, [0, 0, z0], [t, s, c], 2, 1, tr.dup)
        hp = them('HÔNG P', vt, [r - t, 0, z0], [r, s, c], 2, -1, tr.dup)
        if bep
          day = them('ĐÁY', vt, [0, 0, chan], [r, s, chan + t], 0, 1, tr + [[1, 1]] + { 'T' => [0, -1], 'P' => [0, 1] }.select { |q, _| u['dau_lo'].to_s.include?(q) }.values)   # dau lo ra ngoai moi dan
          ghep(ht, 2, -1, day); ghep(hp, 2, -1, day)
        else
          day = them('ĐÁY', vt, [t, 0, chan], [r - t, ye, chan + t], 0, 1, tr.dup)
          ghep(day, 0, -1, ht); ghep(day, 0, 1, hp)
        end
        zt = c
        if noc == 'tam'
          no = them('NÓC', vt, [t, 0, cn - t], [r - t, ye, cn], 0, -1, tr.dup)
          ghep(no, 0, -1, ht); ghep(no, 0, 1, hp); zt = cn - t
          them('CHỈ NÓC', vt, [t, 0, cn], [r - t, (u['chi_noc'] || 50).to_f, c], 0, 1, tr.dup) if (ha - t).abs < 0.01
        end
        c = cn
        khung_chan(u, r, s, chan, bep, ht, hp) if chan > 0 && u['khung_chan'] != false
        # --- chia khoang ---
        kh = u['khoang'] || [{}]; n = kh.size
        long = r - 2 * t - (n - 1) * t
        co = kh.map { |k| (k['r'] || 0).to_f }.inject(0.0, :+); nn = kh.count { |k| k['r'].nil? }
        du = long - co
        raise "#{u['ten']}: tong khoang #{co} khac long #{long.round(1)}" if nn.zero? && du.abs > 0.5
        raise "#{u['ten']}: khoang con lai #{(du / [nn, 1].max).round(1)} khong hop le" if nn > 0 && du / nn < 40
        zd = chan + t; xs = []; x = t; vach = [ht]
        kh.each_with_index do |k, i|
          w = (k['r'] || du / nn).to_f; xs << [x, x + w]; x += w
          if i < n - 1
            v = them('XẮN', vt, [x, 0, zd], [x + t, ye, zt], 2, 1, tr.dup)
            ghep(v, 2, -1, day); ghep(v, 2, 1, no) if no
            vach << v; x += t
          end
        end
        vach << hp
        hau(u, r, s, c, chan, xs, ht, hp, day, bep) unless u['hau'] == false
        # --- thanh giang (ba) ---
        if noc == 'ba'
          xs.each_with_index do |(xa, xb), i|
            [[t, 2 * t], [ye - 0.5 - t, ye - 0.5]].each do |ya, yb|
              g = them('BẠ', vt, [xa, ya, c - ba], [xb, yb, c], 0, 1, [[2, -1]])
              ghep(g, 0, -1, vach[i]); ghep(g, 0, 1, vach[i + 1])
            end
          end
        end
        @moc = []
        kh.each_with_index { |k, i| khoang(u, k, i, xs[i], vach[i], vach[i + 1], n, r, s, c, chan, zd, zt, ye, noc == 'ba' ? ba : 0) }
        moc_tay(u, xs, vach, r)
      end

      # Moc tay: khong mong. Cac khoang ke nhau cung cao -> 1 thanh lien, khoet xan giua; hong giap thung ben -> khoet hong, ra het mat ngoai;
      # hong lo va xan cuoi -> ti vao mat trong
      def moc_tay(u, xs, vach, r)
        nhom = []
        @moc.each { |i, z| g = nhom.last; g && g[1] == i - 1 && (g[2] - z).abs < 0.05 ? g[1] = i : nhom << [i, i, z] }
        nhom.each do |i, j, z|
          a = xs[i][0]; b = xs[j][1]
          if i.zero? && giap?(u, 'T', z - 50, z) then a = 0.0; khoet(vach[0], z - 50, z) end
          if j == xs.size - 1 && giap?(u, 'P', z - 50, z) then b = r; khoet(vach.last, z - 50, z) end
          (i + 1..j).each { |q| khoet(vach[q], z - 50, z) }
          them('MÓC TAY', @vl['than'], [a, 0, z - 50], [b, @t, z], 0, 1, [[2, 1]])
        end
      end

      def khung_chan(u, r, s, chan, bep, ht, hp)
        t = @t; ye = s - @c['tu']['lui_lung']; vc = @vl['chan']
        if bep   # chan nhua + 1 thanh len phia truoc, lui 1 chieu day van
          them('LEN CHÂN', @vl['len'] || @vl['canh'], [0, t, 0], [r, 2 * t, chan], 0, -1, [[2, -1]])
          return
        end
        y = 0.0; nh = u['do_day'] ? 'ĐỠ ĐÁY' : 'LEN CHÂN'
        unless u['do_day']
          l = @len[u['ten']]; them(nh, @vl['len'] || @vl['than'], [l[0], 0, 0], [l[1], t, chan], 0, -1, [[2, -1]]) if l
          khoet(ht, 0, chan) if giap?(u, 'T', 0, chan)
          khoet(hp, 0, chan) if giap?(u, 'P', 0, chan)
          y = t
        end
        yb = ye - 5.5
        them(nh, vc, [t, y, 0], [r - t, y + t, chan], 0, -1, [])
        them(nh, vc, [t, yb - t, 0], [r - t, yb, chan], 0, -1, [])
        b = (u['do_day'] ? 400.0 : @c['tu']['khoang_len_chan'].to_f); l = r - 3 * t; k = [(l / b).ceil, 1].max
        (0..k).each { |i| xx = t + l * i / k; them(nh, vc, [xx, y + t, 0], [xx + t, yb - t, chan], 1, 1, []) }
      end

      def hau(_u, r, s, c, chan, xs, ht, hp, day, bep)
        h = @c['ranh_hau']; t = @t; an = h['an_vao_hong'].to_f; ye = s - @c['tu']['lui_lung']
        y1 = ye; y2 = ye + @th; z1 = bep ? chan + t - 9 : chan; z2 = c
        rg = @th + 0.5; yr = y1 - 0.25
        q = h['qua_dau'].to_f; lop = @c['layer']['ranh_hau']
        ranh(ht, lop, [t, yr, (bep ? chan + t : z1) - q], [t, yr + rg, z2 + q], 1, h['sau'])
        ranh(hp, lop, [r - t, yr, (bep ? chan + t : z1) - q], [r - t, yr + rg, z2 + q], -1, h['sau'])
        ranh(day, lop, [t - an - q, yr, chan + t], [r - t + an + q, yr + rg, chan + t], 1, h['sau']) if bep
        # chia hau tai tim vach dung khi qua kho van
        kv = @c['van']['kho'].map { |v| v - 2 * @c['nesting']['le'] }
        moc = [t - an]; cuoi = r - t + an; tim = xs[0..-2].map { |x| x[1] + t / 2 }
        while cuoi - moc.last > kv[0]
          m = tim.select { |v| v > moc.last + 50 && v - moc.last <= kv[0] }.max
          unless m
            @canh_bao << "#{@u['ten']}: hau rong #{(cuoi - moc.last).round} qua kho #{kv[0]} ma khong co vach de noi" if cuoi - moc.last > kv[0]
            break
          end
          moc << m
        end
        moc << cuoi
        moc.each_cons(2) { |a, b| them('HẬU', @vl['hau'], [a, y1, z1], [b, y2, z2], 2, -1, []) }
      end

      def cao_do(v, zd, zt)
        return [] if v.nil?
        return v.map { |z| zd + z.to_f } if v.is_a?(Array)
        n = v.to_i; b = (zt - zd - n * @t) / (n + 1)
        (1..n).map { |i| zd + b * i + @t * (i - 1) }
      end

      def khoang(u, k, i, x, vt, vp, n, r, _s, c, chan, zd, zt, ye, ba)
        t = @t; khe = (u['khe'] || @c['canh']['khe_giua']).to_f; lot = u['lot']
        yd = (lot ? @tcanh + 2 : 0.0) + (k['lui'] || 0).to_f
        ds = []
        cao_do(k['dot_cd'], zd, zt).each do |z|
          d = them('ĐỢT CĐ', @vl['than'], [x[0], yd, z], [x[1], ye, z + t], 0, 1, [[1, -1]])
          ghep(d, 0, -1, vt); ghep(d, 0, 1, vp); ds << z
        end
        ds << thung_hoc(u, k['thung_hoc'], x, vt, vp, zd, ye) if k['thung_hoc']
        cd = @c['chot_dot']
        cao_do(k['dot'], zd, zt).each do |z|
          them('ĐỢT', @vl['than'], [x[0], yd, z], [x[1], ye, z + t], 0, 1, [[1, -1]], 'Đợt'); ds << z
          [[vt, x[0], 1], [vp, x[1], -1]].each do |v, xx, ph|
            [yd + cd['cach_mep_dot'], ye - cd['cach_mep_dot']].each do |y|
              v.ct << { :loai => 'lo', :lop => @c['layer']['chot_dot'], :tam => [xx + @o[0], y + @o[1], z - cd['duoi_dot'] + @o[2]], :d => cd['D'].to_f, :sau => cd['sau'].to_f, :phia => ph }
            end
          end
        end
        (cao_do(k['dot_cd'], zd, zt) + cao_do(k['dot'], zd, zt)).each do |z|
          raise "#{u['ten']} khoang #{i + 1}: dot o cao #{(z - zd).round} vuot long tu cao #{(zt - zd).round}" if z < zd - 0.01 || z + t > zt + 0.01
        end
        ds.sort.each_cons(2) { |a, b| @canh_bao << "#{u['ten']} khoang #{i + 1}: 2 dot chong/sat nhau (#{a.round}, #{b.round})" if b - a < t + 20 }
        # --- vung mat canh ---
        kb = khe / 2
        if lot
          xa = x[0] + kb + 0.5; xb = x[1] - kb - 0.5; za = zd + kb; zb = zt - (ba > 0 ? ba : 0) - kb; y1 = 0.0
        else
          xa = i.zero? ? kb : x[0] - t / 2 + kb
          xb = i == n - 1 ? r - kb : x[1] + t / 2 - kb
          za = chan + kb; zb = c - kb; y1 = -@tcanh
        end
        zb = c - (u['ho_dinh'] || 0).to_f if u['ho_dinh']
        lt = lot ? 'C' : (i.zero? ? 'A' : 'B'); lp = lot ? 'C' : (i == n - 1 ? 'A' : 'B')
        z = za
        (k['hoc'] || []).each_with_index do |h, j|
          cao = (h['cao'] || raise("#{u['ten']}: hoc thieu cao")).to_f
          f = them("MẶT HỘC #{j + 1}", @vl['canh'], [xa, y1, z], [xb, y1 + @tcanh, z + cao], 2, 1, bon_canh, 'Cánh')
          f.them['hoc'] = j + 1
          hoc_keo(u, h, j + 1, x, z, cao, zd, ye, lot ? @tcanh + 2 : 0.0)
          z += cao + khe
        end
        raise "#{u['ten']} khoang #{i + 1}: tong mat hoc cao hon thung #{(z - khe - zb).round}" if z - khe > zb + 0.5 && (k['hoc'] || []).any?
        if k['moc_tay'] && (k['hoc'] || []).any?
          raise "#{u['ten']} khoang #{i + 1}: moc_tay khong dung duoc voi canh lot long" if lot
          z = z - khe + 26; @moc << [i, z]
        end
        return if (k['canh'] || 0).to_i.zero? || u['canh_chung']
        so = k['canh'].to_i; w = (xb - xa - (so - 1) * khe) / so; h = zb - z
        return @canh_bao << "#{u['ten']} khoang #{i + 1}: khong con cho cho canh (#{h.round})" if h < 80
        @canh_bao << "#{u['ten']} khoang #{i + 1}: canh rong #{w.round} > 600, nen chia canh" if w > 600.5
        so.times do |q|
          a = xa + q * (w + khe); ben = so == 1 ? (k['ban_le'] || 'T') : (q < so / 2.0 ? 'T' : 'P')
          canh(a, a + w, z, zb, y1, ben, ben == 'T' ? lt : lp, ds)
        end
      end

      def bon_canh; [[0, -1], [0, 1], [2, -1], [2, 1]]; end

      def canh(xa, xb, za, zb, y1, ben, loai, ds)
        bl = @c['ban_le']; h = zb - za
        f = them("CÁNH #{ben}", @vl['canh'], [xa, y1, za], [xb, y1 + @tcanh, zb], 2, 1, bon_canh, 'Cánh')
        n = (bl['so_luong'].find { |q| h <= q[0] } || [0, 5 + ((h - 2500) / 500).ceil])[1]
        cd = (h < 700 ? bl['cach_dau_thap'] : bl['cach_dau']).to_f; cd = h / 4 if cd * 2 + 60 > h
        vz = (0...n).map { |i| za + cd + (h - 2 * cd) * i / (n - 1) }
        # Ne dot: ban le giua khong trung dot (de ban le vao hong)
        vz = vz.each_with_index.map do |z, i|
          next z if i.zero? || i == n - 1
          d = ds.map { |q| q + @t / 2 }.find { |q| (q - z).abs < bl['ne_dot'] - 0.01 }
          d ? (z >= d ? d + bl['ne_dot'] : d - bl['ne_dot']) : z
        end
        [vz.first, vz.last].each { |z| ds.each { |q| @canh_bao << "#{f.ten}: ban le dau canh sat dot, can doi" if (q + @t / 2 - z).abs < 35 } }
        x = ben == 'T' ? xa + bl['tam_cach_mep'] : xb - bl['tam_cach_mep']
        vz.each { |z| f.ct << { :loai => 'lo', :lop => @c['layer']['coc'], :tam => [x + @o[0], y1 + @tcanh + @o[1], z + @o[2]], :d => bl['D'].to_f, :sau => bl['sau'].to_f, :phia => 1, :ten => bl['loai'][loai] } }
        f.them['ban_le'] = loai; f.them['so_ban_le'] = n; f.them['ben'] = ben
        # duong danh dau huong mo (dinh V o canh doi dien ban le)
        xh = ben == 'T' ? xa : xb; xo = ben == 'T' ? xb : xa
        f.them['mo'] = [[xh, y1, za], [xo, y1, (za + zb) / 2], [xh, y1, zb]].map { |p| p.each_with_index.map { |v, i| v + @o[i] } }
      end

      # Thung hoc lot trong, giau sau canh: lui 70, thut moi ben 45 de tranh ban le (do tu tu mau)
      def thung_hoc(u, h, x, vt, vp, zd, ye)
        t = @t; th = @vl['than']; cot = (h['cot'] || 1).to_i; tang = (h['tang'] || 1).to_i; lui = (h['lui'] || 70).to_f; b = (h['thut'] || 45).to_f
        cao = (h['cao'] || raise("#{u['ten']}: thung_hoc thieu cao")).to_f; zt = zd + cao; hh = cao / tang
        raise "#{u['ten']}: tang hoc cao #{hh.round} < 150" if hh < 150
        d = them('ĐỢT CĐ THÙNG HỘC', th, [x[0], lui, zt], [x[1], ye, zt + t], 0, -1, [[1, -1]])
        ghep(d, 0, -1, vt); ghep(d, 0, 1, vp)
        day = @tams.reverse.find { |q| q.vt == 'ĐÁY' && q.them['tu'] == u['ten'] }
        them('NẸP THÙNG HỘC T', @vl['canh'], [x[0], lui, zd], [x[0] + b, lui + t, zt], 2, 1, [[0, 1]])
        them('NẸP THÙNG HỘC P', @vl['canh'], [x[1] - b, lui, zd], [x[1], lui + t, zt], 2, 1, [[0, -1]])
        xa = x[0] + b; xb = x[1] - b; w = (xb - xa - (cot - 1) * t) / cot; y0 = lui + t
        vs = [xa - t] + (1...cot).map { |i| xa + i * w + (i - 1) * t } + [xb]
        vs = vs.each_with_index.map do |v, i|
          q = them('VÁCH THÙNG HỘC', th, [v, y0, zd], [v + t, ye, zt], 2, i == cot ? -1 : 1, [])
          ghep(q, 2, -1, day); ghep(q, 2, 1, d); q
        end
        n = 0
        tang.times do |r|
          z = zd + r * hh
          # 1 thanh moc tay lien qua moi vach, vach khoet ho mep truoc, khong mong (do 4 file mau)
          them("THÙNG HỘC MÓC TAY #{r + 1}", th, [xa - t, y0, z + hh - 50], [xb + t, y0 + t, z + hh], 0, -1, [[2, -1]])
          vs.each { |q| khoet(q, z + hh - 50, z + hh) }
          cot.times do |i|
            c = [xa + i * (w + t), xa + i * (w + t) + w]; n += 1
            fa = i.zero? ? xa + 2 : c[0] - t / 2 + 1; fb = i == cot - 1 ? xb - 2 : c[1] + t / 2 - 1
            f = them("MẶT HỘC TRONG #{n}", @vl['canh'], [fa, lui, z + 2], [fb, y0, z + hh - 26], 2, 1, bon_canh)
            f.them['hoc'] = n
            hoc_keo(u, h.merge('hop' => h['hop'] || ((hh - 86.5) / 10).floor * 10), "T#{n}", c, z, hh, zd, ye, y0)
          end
        end
        zt
      end

      def hoc_keo(u, h, so, x, zm, cao, zd, ye, y0)
        k = @c['hoc_keo']; ten = h['ray'] || 'ray_bi'; q = k[ten] || raise("Khong biet ray #{ten}")
        t = @t; ho = q['ho'].to_f; dc = q['day_cao'].to_f
        l = (h['dai'] || k['ray_dai'].select { |v| v <= ye - y0 - 10 }.max || 0).to_f
        raise "#{u['ten']}: khong du sau cho ray" if l < 200 || l > ye - y0
        z0 = [zm + k['cach_day_mat'], zd + 10].max
        hh = (h['hop'] || [((cao - k['cach_day_mat'] - 30) / 10).floor * 10, k['hop_max']].min).to_f
        return @canh_bao << "#{u['ten']} hoc #{so}: mat hoc #{cao} qua thap" if hh < 60
        xa = x[0] + ho; xb = x[1] - ho; tag = q['layer']; v = @vl['hoc']; nh = "HỘC #{so}"
        a = them("#{nh} HỒI T", v, [xa, y0, z0], [xa + t, y0 + l, z0 + hh], 1, 1, [[2, 1], [2, -1]], tag)
        b = them("#{nh} HỒI P", v, [xb - t, y0, z0], [xb, y0 + l, z0 + hh], 1, -1, [[2, 1], [2, -1]], tag)
        zz = z0 + dc + @th
        tr = them("#{nh} THANH TRƯỚC", v, [xa + t, y0, zz], [xb - t, y0 + t, z0 + hh], 0, 1, [[2, 1]], tag)
        sa = them("#{nh} THANH SAU", v, [xa + t, y0 + l - t, zz], [xb - t, y0 + l, z0 + hh], 0, -1, [[2, 1]], tag)
        [tr, sa].each { |p| ghep(p, 0, -1, a); ghep(p, 0, 1, b) }
        an = k['day_an_hong'].to_f
        them("#{nh} ĐÁY", @vl['hau'], [xa + t - an, y0, z0 + dc], [xb - t + an, y0 + l, zz], 0, 1, [], tag)
        rg = @th + k['ranh_day']['cong']; e = (rg - @th) / 2; qd = 3
        [[a, xa + t, 1], [b, xb - t, -1]].each do |p, xx, ph|
          ranh(p, @c['layer']['ranh_day_hoc'], [xx, y0 - qd, z0 + dc - e], [xx, y0 + l + qd, z0 + dc - e + rg], ph, k['ranh_day']['sau'])
          ranh(p, @c['layer']['bao_ray'], [xx, y0 - qd, z0], [xx, y0 + l + qd, z0 + q['bao_rong']], ph, q['bao_sau']) if q['bao_rong']
        end
        a.them['ray'] = "#{ten} #{l.to_i}"
      end
    end
  end
end
