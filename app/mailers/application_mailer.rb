class ApplicationMailer < ActionMailer::Base
  layout "mailer"

  append_view_path Rails.root.join("app/views/mailers")

  helper_method :user
  attr_reader :user

  before_action do
    next unless params

    @user = params[:user]
  end

  around_action do |_, action|
    I18n.with_locale(user ? user.ui_settings.ui_locale : AppConfig.default_ui_locale, &action)
  end

  def check(email, body)
    @body = body
    mail(to: email, subject: t(".subject", app: AppConfig.app_name, env: Rails.env))
  end
end
