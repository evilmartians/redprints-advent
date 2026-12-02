module Users
  class AvatarPreview < ApplicationViewComponentPreview
    self.default_preview_template = "users/avatar_preview/default"

    # @!group Initial
    def initial_sm = render_with(user: build_user, decorative: false, size: :sm)

    def initial_md = render_with(user: build_user, decorative: false, size: :md)

    def initial_lg = render_with(user: build_user, decorative: false, size: :lg)
    # @!endgroup

    # @!group Image
    def image_sm = render_with(user: build_user(avatar: "alien.jpeg"), decorative: false, size: :sm)

    def image_md = render_with(user: build_user(avatar: "alien.jpeg"), decorative: false, size: :md)

    def image_lg = render_with(user: build_user(avatar: "alien.jpeg"), decorative: false, size: :lg)
    # @!endgroup

    # @!group Decorative (the name is next to the avatar)
    def decorative_initial = render_with(user: build_user, decorative: true, size: :md)

    def decorative_image = render_with(user: build_user(avatar: "alien.jpeg"), decorative: true, size: :md)
    # @!endgroup
  end
end
