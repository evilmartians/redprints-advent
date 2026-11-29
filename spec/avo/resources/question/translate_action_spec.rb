require "rails_helper"

describe Avo::Resources::Question::TranslateAction do
  subject(:action) { described_class.new }

  let_it_be(:question) { create(:question) }

  describe "#handle" do
    specify do
      expect { action.handle(query: [question]) }.to have_enqueued_job(Question::TranslateJob).with(question)

      expect(action.response[:messages]).to include(hash_including(type: :success))
    end
  end
end
