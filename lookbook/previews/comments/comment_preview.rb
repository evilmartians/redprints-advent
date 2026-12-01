module Comments
  class CommentPreview < ApplicationViewComponentPreview
    self.default_preview_template = "comments/comment_preview/default"

    # @!group States
    def default = render_as_viewer(comment: build_comment, editable: false)

    def long = render_as_viewer(comment: build_comment(body: "<p>Kitchen tables are the best desks.</p><p>Mine is next to the window, and in December I watch the snow while I wait for the build. My cat likes it too.</p>"), editable: false)

    def with_reactions = render_as_viewer(comment: build_comment(reactions: build_reactions(like: [viewer], heart: [build_user(name: "Carol", id: 900_102)])), editable: false)

    def own = render_as_viewer(comment: build_comment(user: viewer), editable: true)

    def edited = render_as_viewer(comment: build_comment(edited_at: Time.zone.local(AppConfig.advent_year, 12, 1, 18, 45)), editable: false)

    def own_with_reactions = render_as_viewer(comment: build_comment(user: viewer, reactions: build_reactions(like: [build_user(name: "Bob", avatar: "cat.jpeg", id: 900_101)], bulb: [build_user(name: "Carol", id: 900_102)])), editable: true)
    # @!endgroup
  end
end
