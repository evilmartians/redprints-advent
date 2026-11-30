class QuestionsController < ApplicationController
  def index
    @dates = AppConfig.advent_dates
    @questions = Question.december
      .active
      .with_attached_cover
      .with_user_info(current_user)
      .includes(latest_replies: {user: {avatar_attachment: :blob}})
      .index_by(&:publish_date)
  end

  def show
    scope = Question.with_attached_cover
    scope = scope.december.active unless current_user.admin?

    @question = scope.find(params[:id])
    author = {user: {avatar_attachment: :blob}}
    @replies = @question.replies
      .order(created_at: :desc, id: :desc)
      .includes(:rich_text_body, :subscriptions, author, reactions: author, comments: [:rich_text_body, author, {reactions: author}])

    @reply = @question.replies.find_by(user: current_user)

    @question.visit!(current_user)
  end
end
