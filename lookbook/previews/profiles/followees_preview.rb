module Profiles
  class FolloweesPreview < ApplicationViewComponentPreview
    self.default_preview_template = "profiles/followees_preview/default"

    # @!group States
    def empty = render_as_viewer(followees: [])

    def with_followees = render_as_viewer(followees: [
      build_user(name: "Bob Cat", avatar: "cat.jpeg", id: 900_101),
      build_user(name: "Carol Martian", id: 900_102),
      build_user(name: "Dave", id: 900_103)
    ])
    # @!endgroup
  end
end
