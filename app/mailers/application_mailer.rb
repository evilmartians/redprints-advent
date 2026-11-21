class ApplicationMailer < ActionMailer::Base
  default from: "from@example.com"
  layout "mailer"

  append_view_path Rails.root.join("app/views/mailers")

  helper_method :user
  attr_reader :user

  before_action do
    next unless params

    @user = params[:user]
  end
end
