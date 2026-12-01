module Shared
  class PresencePreview < ApplicationViewComponentPreview
    self.default_preview_template = "shared/presence_preview/default"

    def default = render_as_viewer(stream: [:lookbook, :presence], id: "lookbook_presence")
  end
end
