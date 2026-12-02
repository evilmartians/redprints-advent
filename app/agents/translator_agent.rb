class TranslatorAgent < ApplicationAgent
  instructions locales: -> { TranslatorAgent.locale_names }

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

  def detect
    with_instructions(RubyLLM.render_prompt("translator_agent/detect", locales: self.class.locale_names))
      .with_schema(
        type: "object",
        properties: {locale: {type: "string", enum: [*AppConfig.content_locales, "other"]}},
        required: ["locale"],
        additionalProperties: false
      )
      .ask({fields:}.to_json)
  end

  def self.detect!(record)
    data = new(fields: record.translatable_fields).detect.parsed
    raise RubyLLM::Error, "Unexpected detection response" unless data.is_a?(Hash) && data["locale"].is_a?(String)

    record.update!(original_locale: data["locale"]) unless data["locale"] == "other"
  rescue JSON::ParserError
    raise RubyLLM::Error, "Unexpected detection response"
  end

  def self.locale_names = AppConfig.content_locales.map { "#{it} (#{CLDRLite.language_name(it)})" }
end
