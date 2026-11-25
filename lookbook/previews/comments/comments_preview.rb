module Comments
  class CommentsPreview < ApplicationViewComponentPreview
    self.default_preview_template = "comments/comments_preview/default"

    # @!group States
    def empty = render_as_viewer(reply: build_reply)

    def with_comments = render_as_viewer(reply: build_reply(comments: [
      build_comment(reactions: build_reactions(like: [viewer, build_user(name: "Carol", id: 900_102)], laugh: [build_user(name: "Carol", id: 900_102)])),
      build_comment(user: build_user(name: "Carol", id: 900_102), body: "<p>Mine is a <strong>windowsill</strong>.</p>", id: 900_302),
      build_comment(user: viewer, body: "Show us the view!", id: 900_303, reactions: build_reactions(heart: [build_user(name: "Bob", avatar: "cat.jpeg", id: 900_101), build_user(name: "Carol", id: 900_102)]))
    ]))
    # @!endgroup
  end
end
