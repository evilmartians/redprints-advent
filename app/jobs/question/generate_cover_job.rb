class Question
  class GenerateCoverJob < ApplicationJob
    retry_on RubyLLM::RateLimitError, RubyLLM::OverloadedError, RubyLLM::ServiceUnavailableError, wait: :polynomially_longer, attempts: 3

    def perform(question, prompt = nil)
      Question::CoverGeneratorAgent.generate!(question, prompt:)
    end
  end
end
