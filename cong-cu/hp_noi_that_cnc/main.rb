# HP NOI THAT CNC - menu
dir = File.dirname(__FILE__).dup.force_encoding('UTF-8')
%w[tinh ve kiem].each { |f| Sketchup.require(File.join(dir, f)) }
module HP
  module NoiThat
    unless file_loaded?(__FILE__)
      m = UI.menu('Plugins').add_submenu('HP Noi That CNC')
      m.add_item('Dung tu tu file SPEC...') do
        f = UI.openpanel('Chon file SPEC tu (.json)', '', 'JSON|*.json||')
        if f
          r = dung_file(f)
          UI.messagebox("Da dung #{r[:so_tam]} tam. Canh bao: #{r[:canh_bao].size}\n" + r[:canh_bao].first(10).join("\n"))
        end
      end
      m.add_item('Kiem mo hinh') do
        r = kiem
        UI.messagebox("So tam: #{r[:so_tam]}\nChong nhau: #{r[:chong].size}\nQua kho van: #{r[:qua_kho].size}\nBi sua tay: #{r[:sua_tay].size}\nVa cham mo canh: #{r[:va_mo_canh].size}\n" + (r[:chong] + r[:qua_kho] + r[:sua_tay] + r[:va_mo_canh]).first(12).map(&:to_s).join("\n"))
      end
      m.add_item('Xuat TAM.JSON...') do
        k = kiem[:sua_tay]
        next UI.messagebox("Co #{k.size} tam bi sua tay, so lieu cat khong con dung. Hay sua SPEC va dung lai:\n" + k.first(12).join("\n")) unless k.empty?
        f = UI.savepanel('Luu TAM.JSON', '', 'TAM.json')
        UI.messagebox("Da xuat #{xuat_tam(f)} tam") if f
      end
      m.add_item('An/hien canh') { an_canh }
      file_loaded(__FILE__)
    end
  end
end
