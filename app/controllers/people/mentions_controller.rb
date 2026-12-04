module People
  class MentionsController < ApplicationController
    def index
      @users = User.with_attached_avatar.order(:name)

      expires_in 5.minutes
      render layout: false if stale?(@users)
    end
  end
end
