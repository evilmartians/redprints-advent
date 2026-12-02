module Questions
  class CalendarPreview < ApplicationViewComponentPreview
    self.default_preview_template = "questions/calendar_preview/default"
    layout "lookbook/page_preview"

    # @!group States
    def no_questions = render_as_viewer(dates: AppConfig.advent_dates, questions: {})

    def first_week
      questions = (1..7).to_h do |day|
        question = build_question(day:, title: TITLES[day - 1], cover: "#{(day % 3) + 1}.jpeg", repliers: (day < 6) ? build_repliers.first(6 - day) : [])
        question.answered = day.in?([1, 3])
        question.seen = day != 2
        [question.publish_date, question]
      end

      render_as_viewer(dates: AppConfig.advent_dates, questions:)
    end

    def first_day = render_as_viewer(dates: AppConfig.advent_dates, questions: {Date.new(AppConfig.advent_year, 12, 1) => build_question(cover: "1.jpeg").tap { it.seen = true }})
    # @!endgroup

    TITLES = [
      "Show us your workplace",
      "Coffee or tea?",
      "Book of the year",
      "Your favorite tool",
      "A bug you remember",
      "Song of the year",
      "Your best talk"
    ].freeze
  end
end
