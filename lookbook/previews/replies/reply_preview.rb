module Replies
  class ReplyPreview < ApplicationViewComponentPreview
    self.default_preview_template = "replies/reply_preview/default"

    # @!group States
    def default = render_as_viewer(reply: build_reply, editable: false, subscribed: false)

    def edited = render_as_viewer(reply: build_reply(edited_at: Time.zone.local(AppConfig.advent_year, 12, 1, 18, 45)), editable: false, subscribed: false)

    def with_avatar = render_as_viewer(reply: build_reply(user: build_user(name: "Bob", avatar: "cat.jpeg")), editable: false, subscribed: false)

    def long = render_as_viewer(reply: build_reply(body: "<p>I work from a small room under the roof.</p><p>In winter, it is the warmest room in the house, and I can see the snow on the trees from my desk.</p>"), editable: false, subscribed: false)

    def with_image = render_as_viewer(reply: build_reply(body: "<p>My <strong>desk</strong> this morning:</p>#{image_html("1.jpeg")}"), editable: false, subscribed: false)

    def with_reactions = render_as_viewer(reply: build_reply(reactions: build_reactions(like: [build_user(name: "Bob", avatar: "cat.jpeg", id: 900_101), viewer], heart: [build_user(name: "Carol", id: 900_102)])), editable: false, subscribed: false)

    def with_comments = render_as_viewer(reply: build_reply(comments: [
      build_comment(reactions: build_reactions(like: [viewer, build_user(name: "Carol", id: 900_102)])),
      build_comment(user: viewer, body: "Show us the view!", id: 900_302, reactions: build_reactions(heart: [build_user(name: "Bob", avatar: "cat.jpeg", id: 900_101)]))
    ]), editable: false, subscribed: false)

    def own = render_as_viewer(reply: build_reply(user: viewer), editable: true, subscribed: false)

    def subscribed = render_as_viewer(reply: build_reply, editable: false, subscribed: true)

    def own_with_reactions = render_as_viewer(reply: build_reply(user: viewer, reactions: build_reactions(like: [build_user(name: "Bob", avatar: "cat.jpeg", id: 900_101), build_user(name: "Carol", id: 900_102)], confetti: [build_user(name: "Bob", avatar: "cat.jpeg", id: 900_101)])), editable: true, subscribed: false)
    # @!endgroup
  end
end
