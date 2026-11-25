class QuestionsController < ApplicationController
  def index
    @dates = AppConfig.advent_dates
    @questions = Question.december
      .active
      .with_attached_cover
      .with_user_info(current_user)
      .index_by(&:publish_date)
  end

  def show
    scope = Question.with_attached_cover
    scope = scope.december.active unless current_user.admin?

    @question = scope.find(params[:id])
    @replies = @question.replies
      .includes(:user, :rich_text_body, reactions: :user, comments: [:user, :rich_text_body, {reactions: :user}])

    @reply = @question.replies.find_by(user: current_user)

    @question.visit!(current_user)
  end
end
