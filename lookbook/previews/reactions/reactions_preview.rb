module Reactions
  class ReactionsPreview < ApplicationViewComponentPreview
    self.default_preview_template = "reactions/reactions_preview/default"

    # @!group States
    def empty = render_as_viewer(reactable: build_reply)

    def with_reactions = render_as_viewer(reactable: build_reply(reactions: build_reactions(like: [bob, carol], heart: [bob], confetti: [dave])))

    def with_my_reactions = render_as_viewer(reactable: build_reply(reactions: build_reactions(like: [bob, carol, viewer], heart: [viewer], bulb: [dave])))

    def own_reply = render_as_viewer(reactable: build_reply(user: viewer, reactions: build_reactions(like: [bob, carol], robot: [dave])))
    # @!endgroup

    private

    def build_reactions(**users_by_kind)
      reactions = users_by_kind.flat_map do |kind, users|
        users.map { Reaction.new(kind:, user: it, user_id: it.id) }
      end
      reactions.each.with_index(900_200) { |reaction, id| reaction.id = id }
    end

    def bob = build_user(name: "Bob", avatar: "cat.jpeg", id: 900_101)

    def carol = build_user(name: "Carol", id: 900_102)

    def dave = build_user(name: "Dave", id: 900_103)
  end
end
