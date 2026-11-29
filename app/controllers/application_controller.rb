class ApplicationController < ActionController::Base
  include Authenticated
  include Personalized

  impersonates :user

  allow_browser versions: :modern

  stale_when_importmap_changes

  rescue_from RubyLLM::Error, with: :llm_unavailable

  private

  def llm_unavailable
    respond_to do |format|
      format.turbo_stream do
        flash.now[:alert] = t("errors.llm_unavailable")
        render turbo_stream: turbo_stream.update("flash", partial: "layouts/flash"), status: :service_unavailable
      end
      format.html { redirect_back_or_to root_path, alert: t("errors.llm_unavailable") }
    end
  end
end
