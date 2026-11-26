require "rails_helper"

describe QuestionMailer do
  describe "#published" do
    let_it_be(:user) { create(:user) }
    let_it_be(:question) { create(:question, title: "Book of the year", body: "<p>Which book would you recommend?</p>", publish_day: 4) }

    let(:mail) { described_class.with(user:, question:).published }

    specify do
      expect(mail.to).to eq([user.email])
      expect(mail.subject).to eq("#{AppConfig.app_name}: day 4 is open!")
      expect(mail.html_part.body.decoded).to include("Book of the year", "Which book would you recommend?", "/questions/#{question.id}")
      expect(mail.text_part.body.decoded).to include("Book of the year", "/questions/#{question.id}")
    end
  end
end
