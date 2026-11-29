require "rails_helper"

describe Question::CoverGeneratorAgent do
  describe ".generate!" do
    let_it_be(:question) { create(:question, :with_cover, title: "Book of the year", body: "<p>Which book would you recommend?</p>") }

    before { RubyLLM::Test.stub_paint(Rails.root.join("spec/fixtures/images/2.jpeg")) }

    specify "replaces the cover with a generated image" do
      stub_const("#{described_class}::REFS_PATH", Pathname(Dir.mktmpdir))

      expect { described_class.generate!(question, prompt: "Show a stack of books") }.to change { question.reload.cover.blob.checksum }

      expect(question.cover.content_type).to eq("image/jpeg")
      expect(question.cover.filename.to_s).to eq("cover-#{question.id}.jpeg")

      request = RubyLLM::Test.paint_requests.last
      expect(request).to include(size: "16:9", with: nil)
      expect(request[:model].id).to eq(LLMConfig.cover_model)
      expect(request[:prompt]).to include("Book of the year", "Which book would you recommend?", "Show a stack of books")
      expect(request[:prompt]).not_to include("style reference")
    end

    specify "uses the reference images" do
      stub_const("#{described_class}::REFS_PATH", Rails.root.join("spec/fixtures/images"))

      described_class.generate!(question)

      request = RubyLLM::Test.paint_requests.last
      expect(request[:with]).to include(Rails.root.join("spec/fixtures/images/1.jpeg").to_s)
      expect(request[:prompt]).to include("style reference")
      expect(request[:prompt]).not_to include("Additional instructions")
    end
  end
end
