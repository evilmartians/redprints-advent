class Question::CoverGeneratorAgent
  REFS_PATH = Rails.root.join("app/agents/question/cover_generator_agent/refs")

  def self.generate!(question, prompt: nil)
    refs = Dir.glob(REFS_PATH.join("*.{png,jpg,jpeg,webp}")).sort

    text = RubyLLM.render_prompt(
      "question/cover_generator_agent/prompt",
      title: question.title,
      body: question.body.to_plain_text,
      prompt: prompt.presence,
      references: refs.any?
    )

    image = RubyLLM.paint(text, model: LLMConfig.cover_model, size: "16:9", with: refs.presence)

    blob = image.to_blob
    content_type = image.mime_type || Marcel::MimeType.for(StringIO.new(blob))

    question.cover.attach(
      io: StringIO.new(blob),
      filename: "cover-#{question.id}#{Rack::Mime::MIME_TYPES.key(content_type)}",
      content_type:
    )
  end
end
