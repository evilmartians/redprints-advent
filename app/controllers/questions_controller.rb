class QuestionsController < ApplicationController
  def index
    @dates = AppConfig.advent_dates
    @questions = Question.december.active.with_attached_cover.index_by(&:publish_date)
  end

  def show
    scope = current_user.admin? ? Question.all : Question.december.active
    @question = scope.with_attached_cover.find(params[:id])
    @replies = @question.replies.includes(:user, :rich_text_body).order(:created_at)
  end
end
