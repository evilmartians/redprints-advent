class ReactionsController < ApplicationController
  before_action :set_reactable, only: :create
  after_action :broadcast_to_viewers, only: %i[create destroy]

  def create
    @reaction = @reactable.reactions.create!(reaction_params.merge(user: current_user))
    ReactionNotifier.with(record: @reaction).deliver
  end

  def destroy
    @reaction = current_user.reactions.includes(reactable: {reactions: {user: {avatar_attachment: :blob}}}).find(params[:id])
    @reactable = @reaction.reactable
    @reactable.reactions.destroy(@reaction)
  end

  private

  def broadcast_to_viewers
    AnyCable::Rails.broadcasting_to_others do
      Turbo::StreamsChannel.broadcast_render_to(@reactable.question, :live, partial: "reactions/live", locals: {reactable: @reactable, kind: @reaction.kind})
    end
  end

  def set_reactable
    reactable_model = params[:reactable].classify.constantize
    scope = reactable_model.includes(reactions: {user: {avatar_attachment: :blob}})
    scope = scope.joins(:question).merge(Question.active) unless current_user.admin?

    @reactable = scope.find(params[reactable_model.model_name.singular_route_key + "_id"])
  end

  def reaction_params
    params.expect(reaction: [:kind])
  end
end
