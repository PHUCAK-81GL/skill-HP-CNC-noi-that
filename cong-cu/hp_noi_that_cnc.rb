# HP NOI THAT CNC - nap plugin (loader)
# Cong dung : dung tu/ke noi that go cong nghiep tu file SPEC (.json), tu sinh mong, ranh hau,
#             ban le, hoc keo, dan canh, nhan; xuat TAM.JSON de xep van, DXF, bang cat.
# Cach dung : Extensions > HP Noi That CNC > Dung tu tu file SPEC... / Kiem mo hinh / Xuat TAM.JSON
# Ngay viet : 2026-12-27
require 'sketchup.rb'
require 'extensions.rb'
module HP
  module NoiThat
    unless defined?(EXT)
      EXT = SketchupExtension.new('HP Noi That CNC', File.join(File.dirname(__FILE__), 'hp_noi_that_cnc', 'main'))
      EXT.version = '1.0.0'
      EXT.creator = 'Nguyen Huu Phuc'
      EXT.description = 'Dung tu go cong nghiep tu SPEC, sinh mong - ranh - ban le - hoc keo, xuat du lieu cat CNC.'
      Sketchup.register_extension(EXT, true)
    end
  end
end
