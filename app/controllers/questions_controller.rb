class QuestionsController < ApplicationController
  def index
    @dates = AppConfig.advent_dates
    @questions = Question.december
      .active
      .with_attached_cover
      .index_by(&:publish_date)
  end

  def show
    scope = Question.with_attached_cover
    scope = scope.december.active unless current_user.admin?

    @question = scope.find(params[:id])
    @replies = @question.replies
      .includes(:user, :rich_text_body)

    @reply = @question.replies.find_by(user: current_user)
  end
end
