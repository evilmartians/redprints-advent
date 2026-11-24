# Keep the embedded files (images) of a rich text when it is updated: an edit must not purge them
ActiveSupport.on_load(:action_text_rich_text) do
  has_many_attached :embeds, dependent: :detach
end
