require "rails_helper"

describe AnalyzeContentJob do
  let_it_be(:reply, reload: true) { create(:reply, body: "<p>Группа крови на рукаве</p>") }

  describe "#perform" do
    specify do
      RubyLLM::Test.stub_response({locale: "ru"})

      described_class.perform_now(reply)

      expect(reply.reload.original_locale).to eq("ru")
    end

    specify "skips a record with a known language" do
      reply.update!(original_locale: "en")

      described_class.perform_now(reply)

      expect(RubyLLM::Test.requests).to be_empty
    end

    specify "LLM error" do
      allow(TranslatorAgent).to receive(:detect!).and_raise(RubyLLM::RateLimitError.new("Rate limit"))

      expect { described_class.perform_now(reply) }.not_to raise_error
      expect(reply.reload.original_locale).to be_nil
    end
  end
end
