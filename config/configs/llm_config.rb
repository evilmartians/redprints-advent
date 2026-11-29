class LLMConfig < ApplicationConfig
  config_name :llm

  attr_config :anthropic_api_key, :gemini_api_key,
    translation_model: "claude-haiku-5-5",
    cover_model: "gemini-3.1-flash-image"
end
