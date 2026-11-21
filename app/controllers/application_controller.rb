class ApplicationController < ActionController::Base
  include Authenticated
  include Personalized

  allow_browser versions: :modern

  stale_when_importmap_changes
end
