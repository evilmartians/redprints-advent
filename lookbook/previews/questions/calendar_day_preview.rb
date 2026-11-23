module Questions
  class CalendarDayPreview < ApplicationViewComponentPreview
    self.default_preview_template = "questions/calendar_day_preview/default"

    # @!group States
    def empty = render_with(date: Date.new(AppConfig.advent_year, 12, 24), question: nil)

    def open = render_with(date: Date.new(AppConfig.advent_year, 12, 1), question: build_question)

    def with_cover = render_with(date: Date.new(AppConfig.advent_year, 12, 1), question: build_question(cover: "1.jpeg"))

    def with_replies = render_with(date: Date.new(AppConfig.advent_year, 12, 1), question: build_question(cover: "1.jpeg", repliers: build_repliers))
    # @!endgroup
  end
end
