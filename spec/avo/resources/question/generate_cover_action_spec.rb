require "rails_helper"

describe Avo::Resources::Question::GenerateCoverAction do
  subject(:action) { described_class.new }

  let_it_be(:question) { create(:question) }

  describe "#handle" do
    specify do
      expect { action.handle(query: [question], fields: {prompt: "Use warm colors"}) }.to have_enqueued_job(Question::GenerateCoverJob).with(question, "Use warm colors")

      expect(action.response[:messages]).to include(hash_including(type: :success))
    end

    specify "without a prompt" do
      expect { action.handle(query: [question], fields: {prompt: ""}) }.to have_enqueued_job(Question::GenerateCoverJob).with(question, "")
    end
  end
end
