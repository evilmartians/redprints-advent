module Notifications
  class BellPreview < ApplicationViewComponentPreview
    self.default_preview_template = "notifications/bell_preview/default"

    # @!group States
    def none = render_as_viewer(count: 0)

    def few = render_as_viewer(count: 3)

    def many = render_as_viewer(count: 12)
    # @!endgroup
  end
end
