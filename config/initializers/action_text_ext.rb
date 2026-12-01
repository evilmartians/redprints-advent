Rails.application.config.to_prepare do
  ActiveSupport.on_load(:action_text_content) { include ActionTextExt::Content }
end
