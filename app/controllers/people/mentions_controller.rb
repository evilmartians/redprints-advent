module People
  class MentionsController < ApplicationController
    def index
      @users = User.with_attached_avatar.order(:name)

      render layout: false
    end
  end
end
