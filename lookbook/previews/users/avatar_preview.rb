module Users
  class AvatarPreview < ApplicationViewComponentPreview
    self.default_preview_template = "users/avatar_preview/default"

    # @!group Initial
    def initial_sm = render_with(user: build_user, size: :sm)

    def initial_md = render_with(user: build_user, size: :md)

    def initial_lg = render_with(user: build_user, size: :lg)
    # @!endgroup

    # @!group Image
    def image_sm = render_with(user: build_user(avatar: "alien.jpeg"), size: :sm)

    def image_md = render_with(user: build_user(avatar: "alien.jpeg"), size: :md)

    def image_lg = render_with(user: build_user(avatar: "alien.jpeg"), size: :lg)
    # @!endgroup
  end
end
