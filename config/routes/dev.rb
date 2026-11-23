namespace :dev do
  if Rails.application.config.action_mailer.delivery_method == :letter_opener_web
    mount LetterOpenerWeb::Engine, at: "/letters"
  end

  mount MissionControl::Jobs::Engine, at: "/jobs"

  if Rails.application.config.lookbook_enabled
    mount Lookbook::Engine, at: "/lookbook"
  end
end
