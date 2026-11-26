module People
  class HeaderPreview < ApplicationViewComponentPreview
    self.default_preview_template = "people/header_preview/default"

    # @!group States
    def default = render_as_viewer(user: build_user(name: "Carol Martian").tap { it.created_at = Time.zone.local(AppConfig.advent_year, 11, 2) })

    def with_avatar = render_as_viewer(user: build_user(name: "Bob Cat", avatar: "cat.jpeg").tap { it.created_at = Time.zone.local(AppConfig.advent_year - 1, 12, 1) })
    # @!endgroup
  end
end
