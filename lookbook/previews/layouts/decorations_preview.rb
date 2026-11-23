module Layouts
  class DecorationsPreview < ApplicationViewComponentPreview
    self.default_preview_template = "layouts/decorations_preview/default"

    def default = render_with
  end
end
