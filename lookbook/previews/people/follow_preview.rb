module People
  class FollowPreview < ApplicationViewComponentPreview
    self.default_preview_template = "people/follow_preview/default"

    # @!group States
    def not_following = render_as_viewer(user: build_user(name: "Bob Cat"), following: false)

    def following = render_as_viewer(user: build_user(name: "Bob Cat"), following: true)
    # @!endgroup
  end
end
