module Questions
  class CalendarCardPreview < ApplicationViewComponentPreview
    self.default_preview_template = "questions/calendar_card_preview/default"

    # @!group States
    def open = render_with(date: Date.new(AppConfig.advent_year, 12, 2), question: build_question(day: 2), answered: false, seen: false)

    def with_cover = render_with(date: Date.new(AppConfig.advent_year, 12, 2), question: build_question(day: 2, cover: "2.jpeg"), answered: false, seen: false)

    def with_replies = render_with(date: Date.new(AppConfig.advent_year, 12, 2), question: build_question(day: 2, cover: "2.jpeg", repliers: build_repliers), answered: false, seen: false)

    def answered = render_with(date: Date.new(AppConfig.advent_year, 12, 2), question: build_question(day: 2, cover: "2.jpeg", repliers: build_repliers), answered: true, seen: false)

    def unseen = render_with(date: Date.new(AppConfig.advent_year, 12, 2), question: build_question(day: 2, cover: "2.jpeg", repliers: build_repliers), answered: false, seen: true)

    def answered_unseen = render_with(date: Date.new(AppConfig.advent_year, 12, 2), question: build_question(day: 2, cover: "2.jpeg", repliers: build_repliers), answered: true, seen: true)
    # @!endgroup
  end
end
