class UserMailer < ApplicationMailer
  def magic_link(token)
    @token = token
    mail(to: user.email, subject: t(".subject", app: t("app.name")))
  end

  def invitation(token)
    @token = token
    mail(to: params.fetch(:email), subject: t(".subject", app: t("app.name")))
  end
end
