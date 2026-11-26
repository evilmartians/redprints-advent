class PeopleController < ApplicationController
  def show
    @user = User.find_by!(nickname: params[:nickname])
    @following = current_user.follows.exists?(followee: @user)
    @replies = @user.replies.active
      .with_rich_text_body_and_embeds
      .includes(:question)
      .order(created_at: :desc)
      .limit(5)
  end
end
