require "rails_helper"

describe Question::TranslateJob do
  let_it_be(:question) { create(:question) }

  specify "translates into all the content languages" do
    expect(TranslatorAgent).to receive(:translate!).with(question, to: AppConfig.content_locales)

    described_class.perform_now(question)
  end
end
