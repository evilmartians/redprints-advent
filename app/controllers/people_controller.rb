class PeopleController < ApplicationController
  def show
    @user = User.find_by!(nickname: params[:nickname])
    @replies = @user.replies.active
      .with_rich_text_body_and_embeds
      .includes(:question)
      .order(created_at: :desc)
      .limit(5)
  end
end
