require "rails_helper"

describe Question::GenerateCoverJob do
  let_it_be(:question) { create(:question) }

  specify do
    expect(Question::CoverGeneratorAgent).to receive(:generate!).with(question, prompt: "Use warm colors")

    described_class.perform_now(question, "Use warm colors")
  end
end
