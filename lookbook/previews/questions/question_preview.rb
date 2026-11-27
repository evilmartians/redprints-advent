module Questions
  class QuestionPreview < ApplicationViewComponentPreview
    self.default_preview_template = "questions/question_preview/default"
    layout "lookbook/page_preview"

    # @!group States
    def with_answers
      question = build_question(cover: "1.jpeg", repliers: build_repliers)

      render_as_viewer(question:, replies: build_replies(question), reply: nil)
    end

    def answered
      question = build_question(cover: "1.jpeg", repliers: build_repliers)
      replies = build_replies(question)
      own = build_reply(user: viewer, body: "<p>A standing desk by the window.</p>").tap do |reply|
        reply.id = 900_014
        reply.question = question
      end

      render_as_viewer(question:, replies: [*replies, own], reply: own)
    end

    def no_answers = render_as_viewer(question: build_question(cover: "1.jpeg"), replies: [], reply: nil)
    # @!endgroup

    private

    def bob = build_user(name: "Bob", avatar: "cat.jpeg", id: 900_101)

    def carol = build_user(name: "Carol", id: 900_102)

    def build_replies(question)
      [
        build_reply(user: bob, body: "<p>My <strong>desk</strong> this morning:</p>#{image_html("2.jpeg")}", reactions: build_reactions(like: [carol, viewer], heart: [carol]), comments: [
          build_comment(user: carol, body: "Nice view!", id: 900_311),
          build_comment(user: viewer, body: "Is it a standing desk?", id: 900_312)
        ]),
        build_reply(user: carol, body: "<p>A kitchen table. The light is great in the morning, and the coffee is close.</p>")
      ].each.with_index(900_011) do |reply, id|
        reply.id = id
        reply.question = question
      end
    end
  end
end
