class LLMConfig < ApplicationConfig
  config_name :llm

  attr_config :anthropic_api_key, :gemini_api_key,
    translation_model: "claude-haiku-5-5",
    cover_provider: "gemini",
    cover_model: "gemini-3.1-flash-image"

  def cover_config = {provider: cover_provider, model: cover_model}
end
