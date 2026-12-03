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
    data = RubyLLM.workflow("translate", id: conversation_id(record)) do
      new(fields: record.translatable_fields, target_locales: to).translate.parsed
    end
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
    data = RubyLLM.workflow("detect", id: conversation_id(record)) do
      new(fields: record.translatable_fields).detect.parsed
    end
    raise RubyLLM::Error, "Unexpected detection response" unless data.is_a?(Hash) && data["locale"].is_a?(String)

    record.update!(original_locale: data["locale"]) unless data["locale"] == "other"
  rescue JSON::ParserError
    raise RubyLLM::Error, "Unexpected detection response"
  end

  def self.conversation_id(record) = "#{record.model_name.param_key}-#{record.id}"
  private_class_method :conversation_id

  def self.locale_names = AppConfig.content_locales.map { "#{it} (#{CLDRLite.language_name(it)})" }
end
