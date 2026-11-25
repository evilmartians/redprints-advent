module Comments
  class CommentsPreview < ApplicationViewComponentPreview
    self.default_preview_template = "comments/comments_preview/default"

    # @!group States
    def empty = render_as_viewer(reply: build_reply)

    def with_comments = render_as_viewer(reply: build_reply(comments: [
      build_comment,
      build_comment(user: build_user(name: "Carol", id: 900_102), body: "<p>Mine is a <strong>windowsill</strong>.</p>", id: 900_302),
      build_comment(user: viewer, body: "Show us the view!", id: 900_303)
    ]))
    # @!endgroup
  end
end
