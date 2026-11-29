RubyLLM.configure do |config|
  config.anthropic_api_key = LLMConfig.anthropic_api_key
  config.gemini_api_key = LLMConfig.gemini_api_key

  config.logger = Rails.logger
end

# Agents keep their prompt templates next to them: app/agents/<agent>/instructions.txt.erb
RubyLLM::Prompt.roots << Rails.root.join("app/agents")
