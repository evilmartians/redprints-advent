class ReactionsController < ApplicationController
  def create
    reply = Reply.where(question: Question.active).find(params[:reply_id])
    reply.reactions.create!(reaction_params.merge(user: current_user))

    redirect_to question_path(reply.question_id)
  end

  def destroy
    reaction = current_user.reactions.find(params[:id])
    reaction.destroy!

    redirect_to question_path(reaction.reactable.question_id), status: :see_other
  end

  private

  def reaction_params
    params.expect(reaction: [:kind])
  end
end
