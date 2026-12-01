module Reactions
  class ReactionsPreview < ApplicationViewComponentPreview
    self.default_preview_template = "reactions/reactions_preview/default"

    # @!group States
    def empty = render_as_viewer(reactable: build_reply, size: :sm)

    def with_reactions = render_as_viewer(reactable: build_reply(reactions: build_reactions(like: [bob, carol], heart: [bob], confetti: [dave])), size: :sm)

    def with_my_reactions = render_as_viewer(reactable: build_reply(reactions: build_reactions(like: [bob, carol, viewer], heart: [viewer], bulb: [dave])), size: :sm)

    def small = render_as_viewer(reactable: build_reply(reactions: build_reactions(like: [bob, carol, viewer], heart: [viewer], bulb: [dave])), size: :xs)

    def own_reply = render_as_viewer(reactable: build_reply(user: viewer, reactions: build_reactions(like: [bob, carol], robot: [dave])), size: :sm)

    def own_reply_without_reactions = render_as_viewer(reactable: build_reply(user: viewer), size: :sm)
    # @!endgroup

    def open_picker
      LookbookController::Current.user = viewer
      render_with_template(template: "reactions/reactions_preview/open_picker", locals: {reactable: build_reply(reactions: build_reactions(like: [bob, viewer], heart: [carol])), size: :sm})
    end

    private

    def bob = build_user(name: "Bob", avatar: "cat.jpeg", id: 900_101)

    def carol = build_user(name: "Carol", id: 900_102)

    def dave = build_user(name: "Dave", id: 900_103)
  end
end
