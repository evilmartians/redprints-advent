class TranslationsController < ApplicationController
  before_action :set_localizable

  def create
    locale = current_ui.content_locale
    TranslatorAgent.translate!(@localizable, to: [locale]) unless @localizable.translated_into?(locale)

    render "#{@localizable.model_name.plural}/translations/create"
  end

  private

  def set_localizable
    localizable_model = params[:localizable].classify.constantize
    scope = localizable_model.all
    scope = localizable_model.joins(:question).merge(Question.active) unless current_user.admin?

    @localizable = scope.find(params[localizable_model.model_name.singular_route_key + "_id"])
  end
end
