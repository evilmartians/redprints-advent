class LookbookController < Lookbook::PreviewController
  include Personalized

  class Current < ActiveSupport::CurrentAttributes
    attribute :user
  end

  helper_method :current_user

  def prepend_application_view_paths
    super
    prepend_view_path(Rails.root.join("lookbook/app/views"))
  end

  def current_user
    Current.user
  end
end
