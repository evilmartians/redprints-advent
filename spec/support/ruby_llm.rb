require "ruby_llm/test"

RubyLLM::Models.singleton_class.prepend(RubyLLM::Test::ResolveWithTestProvider)

module RubyLLM::Test
  module PaintStubs
    def stub_paint(source) = paint_stubs << source

    def paint_stubs = (@paint_stubs ||= [])

    def paint_requests = (@paint_requests ||= [])

    def reset
      super
      paint_stubs.clear
      paint_requests.clear
    end
  end

  singleton_class.prepend(PaintStubs)

  module PaintProvider
    def paint(prompt, model:, **options)
      RubyLLM::Test.paint_requests << {prompt:, model:, **options}
      source = RubyLLM::Test.paint_stubs.shift or
        raise Errors::NoResponseProvidedError, [RubyLLM::Message.new(role: :user, content: prompt)]

      data = source.respond_to?(:read) ? source.read : File.binread(source)
      RubyLLM::Image.new(data: Base64.strict_encode64(data), mime_type: Marcel::MimeType.for(StringIO.new(data)), model: model.id)
    end
  end

  TestProvider.prepend(PaintProvider)
end

RSpec.configure do |config|
  config.before { RubyLLM::Test.reset }
end
