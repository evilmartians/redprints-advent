module Profiles
  class OAuthProvidersController < ApplicationController
    skip_forgery_protection only: :create

    def create
      oauth_provider = current_user.oauth_providers.find_or_create_by(provider: omniauth.provider, uid: omniauth.uid)

      if oauth_provider.persisted?
        redirect_to edit_profile_path, notice: t(".connected", provider: t("auth.providers.#{oauth_provider.provider}"))
      else
        redirect_to edit_profile_path, alert: oauth_provider.errors.full_messages.to_sentence
      end
    end

    def destroy
      oauth_provider = current_user.oauth_providers.find(params[:id])
      oauth_provider.destroy!

      redirect_to edit_profile_path, notice: t(".disconnected", provider: t("auth.providers.#{oauth_provider.provider}"))
    end

    private

    def omniauth
      request.env["omniauth.auth"]
    end
  end
end
