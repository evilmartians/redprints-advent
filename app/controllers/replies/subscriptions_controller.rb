module Replies
  class SubscriptionsController < ApplicationController
    def create
      reply = Reply.active.find(params[:reply_id])
      reply.subscribe(current_user, force: true)

      redirect_to question_path(reply.question_id)
    end

    def destroy
      reply = Reply.active.find(params[:reply_id])
      reply.unsubscribe(current_user)

      redirect_to question_path(reply.question_id), status: :see_other
    end
  end
end
