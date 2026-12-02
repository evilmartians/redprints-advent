module Profiles
  class ProfilePreview < ApplicationViewComponentPreview
    self.default_preview_template = "profiles/profile_preview/default"
    layout "lookbook/page_preview"

    # @!group States
    def default = render_as_viewer(user: viewer, followees:)

    def no_avatar = render_as_viewer(user: viewer.tap { it.avatar.detach }, followees: [])

    def time_zone = render_as_viewer(user: viewer.tap { it.ui_settings.time_zone = "Asia/Tokyo" }, followees:)

    def errors
      viewer.changes_applied
      viewer.nickname = "Eve Smith!"
      viewer.errors.add(:nickname, :invalid)

      render_as_viewer(user: viewer, followees:)
    end
    # @!endgroup

    private

    def followees = [
      build_user(name: "Bob Cat", avatar: "cat.jpeg", id: 900_101),
      build_user(name: "Carol Martian", id: 900_102)
    ]
  end
end
