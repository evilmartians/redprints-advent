module Layouts
  class MaintenancePreview < ApplicationViewComponentPreview
    self.default_preview_template = "layouts/maintenance_preview/default"

    def default = render_with
  end
end
