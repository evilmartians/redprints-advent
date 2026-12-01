module Editable
  extend ActiveSupport::Concern

  included do
    before_update { self.edited_at = Time.current if rich_text_body&.changed? }
  end
end
