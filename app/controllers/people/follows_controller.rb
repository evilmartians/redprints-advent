module People
  class FollowsController < ApplicationController
    before_action :set_followee

    def create
      follow = current_user.follows.create_or_find_by(followee: @followee)

      return head :unprocessable_content unless follow.persisted?

      redirect_back_or_to person_path(@followee.nickname)
    end

    def destroy
      current_user.followees.delete(@followee)

      redirect_back_or_to person_path(@followee.nickname), status: :see_other
    end

    private

    def set_followee
      @followee = User.find_by!(nickname: params[:nickname])
    end
  end
end
