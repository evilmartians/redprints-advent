class AnalyzeContentJob < ApplicationJob
  discard_on RubyLLM::Error, ActiveJob::DeserializationError

  def perform(record)
    TranslatorAgent.detect!(record) if record.original_locale.blank?
  end
end
