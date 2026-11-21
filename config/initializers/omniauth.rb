OmniAuth.class_eval do
  class << self
    attr_accessor :providers
  end

  self.providers = []
end

OmniAuth::Builder.prepend(Module.new do
  def provider(name, ...)
    OmniAuth.providers << name.to_s
    super
  end
end)

OmniAuth.config.logger = Rails.logger

Rails.application.config.middleware.use OmniAuth::Builder do
  provider :developer unless Rails.env.production?

  if GithubConfig.oauth_configured?
    provider :github, GithubConfig.client_id, GithubConfig.client_secret, scope: "user:email"
  end

  if GoogleConfig.oauth_configured?
    provider :google_oauth2, GoogleConfig.client_id, GoogleConfig.client_secret,
      image_aspect_ratio: "square",
      image_size: 128
  end
end
