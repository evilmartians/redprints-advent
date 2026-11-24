module Questions
  class CalendarDayPreview < ApplicationViewComponentPreview
    self.default_preview_template = "questions/calendar_day_preview/default"

    # @!group States
    def empty = render_with(date: Date.new(AppConfig.advent_year, 12, 24), question: nil, answered: false, seen: false)

    def open = render_with(date: Date.new(AppConfig.advent_year, 12, 1), question: build_question, answered: false, seen: false)

    def with_cover = render_with(date: Date.new(AppConfig.advent_year, 12, 1), question: build_question(cover: "1.jpeg"), answered: false, seen: false)

    def with_replies = render_with(date: Date.new(AppConfig.advent_year, 12, 1), question: build_question(cover: "1.jpeg", repliers: build_repliers), answered: false, seen: false)

    def answered = render_with(date: Date.new(AppConfig.advent_year, 12, 1), question: build_question(cover: "1.jpeg", repliers: build_repliers), answered: true, seen: false)

    def unseen = render_with(date: Date.new(AppConfig.advent_year, 12, 1), question: build_question(cover: "1.jpeg", repliers: build_repliers), answered: false, seen: true)

    def answered_unseen = render_with(date: Date.new(AppConfig.advent_year, 12, 1), question: build_question(cover: "1.jpeg", repliers: build_repliers), answered: true, seen: true)
    # @!endgroup
  end
end
