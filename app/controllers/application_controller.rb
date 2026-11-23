class ApplicationController < ActionController::Base
  include Authenticated
  include Personalized

  impersonates :user

  allow_browser versions: :modern

  stale_when_importmap_changes
end
