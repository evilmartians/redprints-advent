module Comments
  class CommentsPreview < ApplicationViewComponentPreview
    self.default_preview_template = "comments/comments_preview/default"

    def states
      LookbookController::Current.user = viewer
      render_with(replies:)
    end

    private

    def replies
      [
        {title: "No comments", reply: build_reply(reactions: build_reactions(like: [bob], heart: [carol]))},
        {title: "Every kind of reaction", reply: build_reply(comments: comments, reactions: build_reactions(like: [viewer, bob], heart: [carol], laugh: [viewer], bulb: [bob], confetti: [bob, carol], robot: [carol])), subscribed: true},
        {title: "No comments, no reactions", reply: build_reply},
        {title: "Own, no comments", reply: build_reply(user: viewer, reactions: build_reactions(like: [bob, carol])), editable: true},
        {title: "Own, no comments, no reactions", reply: build_reply(user: viewer), editable: true},
        {title: "Comments, subscribed", reply: build_reply(comments: comments, reactions: build_reactions(like: [viewer, bob], laugh: [carol])), subscribed: true},
        {title: "One comment", reply: build_reply(comments: comments.first(1))},
        {title: "Own, comments, many reactions", reply: build_reply(user: viewer, comments: comments, reactions: build_reactions(like: [bob, carol], heart: [bob], laugh: [carol], confetti: [bob], bulb: [carol])), editable: true, subscribed: true}
      ].each.with_index(900_001) { |state, id| state[:reply].id = id }
    end

    def comments
      [
        build_comment,
        build_comment(user: carol, body: "Mine is a windowsill.", id: 900_302),
        build_comment(user: viewer, body: "Show us the view!", id: 900_303)
      ]
    end

    def bob = @bob ||= build_user(name: "Bob", avatar: "cat.jpeg", id: 900_101)

    def carol = @carol ||= build_user(name: "Carol", id: 900_102)
  end
end
