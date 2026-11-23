class ApplicationMailer < ActionMailer::Base
  layout "mailer"

  append_view_path Rails.root.join("app/views/mailers")

  helper_method :user
  attr_reader :user

  before_action do
    next unless params

    @user = params[:user]
  end

  def check(email, body)
    @body = body
    mail(to: email, subject: t(".subject", app: t("app.name"), env: Rails.env))
  end
end
