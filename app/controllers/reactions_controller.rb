class ReactionsController < ApplicationController
  before_action :set_reactable, only: :create

  def create
    reaction = @reactable.reactions.create!(reaction_params.merge(user: current_user))
    ReactionNotifier.with(record: reaction).deliver

    redirect_to question_path(@reactable.question)
  end

  def destroy
    reaction = current_user.reactions.find(params[:id])
    reaction.destroy!

    redirect_to question_path(reaction.reactable.question), status: :see_other
  end

  private

  def set_reactable
    reactable_model = params[:reactable].classify.constantize
    scope = reactable_model.all
    scope = reactable_model.joins(:question).merge(Question.active) unless current_user.admin?

    @reactable = scope.find(params[reactable_model.model_name.singular_route_key + "_id"])
  end

  def reaction_params
    params.expect(reaction: [:kind])
  end
end
