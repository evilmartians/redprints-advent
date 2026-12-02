# Keep the embedded files (images) of a rich text when it is updated: an edit must not purge them
ActiveSupport.on_load(:action_text_rich_text) do
  has_many_attached :embeds, dependent: :detach
end

Rails.application.config.after_initialize do
  # There is no config to add additional allowed attributes, so the hack:
  # https://github.com/rails/rails/blob/2d6bf375583e4d3bade8d41df33b41fe82760048/actiontext/app/helpers/action_text/content_helper.rb#L71
  allowed_attributes = Class.new.include(ActionText::ContentHelper).new.sanitizer_allowed_attributes
  ActionText::ContentHelper.allowed_attributes = allowed_attributes + %w[aria-label]
end
