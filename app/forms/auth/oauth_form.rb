require "open-uri"

module Auth
  class OAuthForm < ApplicationForm
    attribute :provider
    attribute :uid
    attribute :email
    attribute :avatar
    attribute :name, default: proc { "" }
    attribute :nickname
    attribute :ui_settings, default: proc { {} }

    before_validation do
      self.email = email&.downcase&.strip
    end

    after_commit :attach_avatar, if: :user

    validates :provider, :uid, :email, presence: true
    validate :registration_allowed

    def submit!
      creds = User::OAuthProvider.find_by(provider:, uid:)
      return creds.user if creds

      @user = User.create_with(name:, nickname:, ui_settings:).find_or_create_by!(email:)
      user.regenerate_auth_token if user.auth_token.blank?
      user.oauth_providers.create_or_find_by!(provider:, uid:)
      user
    end

    private

    attr_reader :user

    def registration_allowed
      return if User::OAuthProvider.exists?(provider:, uid:) || User.exists?(email:)

      case AppConfig.oauth_registration
      when "open" then return
      when "domains" then return if AppConfig.oauth_registration_domains.include?(email.to_s.split("@").last)
      end

      errors.add(:base, :registration_closed)
    end

    def attach_avatar
      return if avatar.blank?
      return if user.avatar.attached?

      user.avatar.attach(io: URI.open(avatar), filename: "avatar.jpg") # rubocop:disable Security/Open
    rescue => error
      Rails.error.report(error, handled: true)
    end
  end
end
