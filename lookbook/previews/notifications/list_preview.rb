module Notifications
  class ListPreview < ApplicationViewComponentPreview
    self.default_preview_template = "notifications/list_preview/default"

    # @!group States
    def empty = render_as_viewer(groups: [])

    def with_notifications
      reply = build_reply(user: viewer)
      comment = build_comment(user: viewer).tap { it.reply = build_reply(user: bob, body: "My desk is by the window.") }

      render_as_viewer(groups: [
        [build_reaction_notification(reactable: reply, user: bob, created_at: 5.minutes.ago, id: 900_501)],
        [
          build_reaction_notification(reactable: reply, user: carol, kind: "heart", created_at: 2.hours.ago, id: 900_502),
          build_reaction_notification(reactable: reply, user: dave, kind: "like", created_at: 3.hours.ago, id: 900_503),
          build_reaction_notification(reactable: reply, user: build_user(name: "Frank", id: 900_104), kind: "heart", created_at: 4.hours.ago, id: 900_504),
          build_reaction_notification(reactable: reply, user: bob, kind: "confetti", created_at: 5.hours.ago, id: 900_505)
        ],
        [build_reaction_notification(reactable: comment, user: carol, kind: "bulb", created_at: 1.day.ago, id: 900_506)]
      ])
    end
    # @!endgroup

    private

    def bob = build_user(name: "Bob", avatar: "cat.jpeg", id: 900_101)

    def carol = build_user(name: "Carol", id: 900_102)

    def dave = build_user(name: "Dave", id: 900_103)
  end
end
