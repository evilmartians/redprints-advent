module Users
  class MentionPreview < ApplicationViewComponentPreview
    # @!group States
    def content = render_with(user: build_user(name: "Bob Cat"))

    def editor = render_with(user: build_user(name: "Bob Cat"))
    # @!endgroup
  end
end
