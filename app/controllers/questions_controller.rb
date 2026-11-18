class QuestionsController < ApplicationController
  def index
    @dates = AppConfig.advent_dates
    @questions = Question.december.with_attached_cover.index_by(&:publish_date)
  end

  def show
    @question = Question.with_attached_cover.find(params[:id])
    @replies = @question.replies.includes(:user, :rich_text_body).order(:created_at)
  end
end
