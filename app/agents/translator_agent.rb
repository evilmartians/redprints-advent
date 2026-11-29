class TranslatorAgent < ApplicationAgent
  instructions locales: -> { AppConfig.content_locales.map { "#{it} (#{CLDRLite.language_name(it)})" } }

  model { LLMConfig.translation_model }

  inputs :fields, :target_locales

  schema do
    string :source_locale, enum: [*AppConfig.content_locales, "other"]
    array :translations do
      object do
        string :locale, enum: AppConfig.content_locales
        string :name
        string :value
      end
    end
  end

  def translate
    ask({fields:, target_locales:}.to_json)
  end

  def self.translate!(record, to:)
    fields = record.translatable_fields
    agent = new(fields:, target_locales: to)

    data = agent.translate.parsed
    raise RubyLLM::Error, "Unexpected translation response" unless data.is_a?(Hash) && data["translations"].is_a?(Array)

    record.original_locale = data["source_locale"] unless data["source_locale"] == "other"

    data["translations"].each do
      record.add_translated_field it["name"], it["value"], it["locale"]
    end

    record.save!
  rescue JSON::ParserError
    raise RubyLLM::Error, "Unexpected translation response"
  end
end
