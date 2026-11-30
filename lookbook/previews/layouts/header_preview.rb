module Layouts
  class HeaderPreview < ApplicationViewComponentPreview
    self.default_preview_template = "layouts/header_preview/default"

    # @!group States
    def guest = render_with

    def signed_in
      LookbookController::Current.user = build_user(avatar: "alien.jpeg", id: 900_100)
      render_with
    end
    # @!endgroup
  end
end
