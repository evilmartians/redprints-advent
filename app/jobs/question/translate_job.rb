class Question
  class TranslateJob < ApplicationJob
    retry_on RubyLLM::RateLimitError, RubyLLM::OverloadedError, RubyLLM::ServiceUnavailableError, wait: :polynomially_longer, attempts: 3

    def perform(question)
      TranslatorAgent.translate!(question, to: AppConfig.content_locales)
    end
  end
end
