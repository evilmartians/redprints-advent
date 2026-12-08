require "rails_helper"

describe DigestMailer do
  describe "#missed" do
    let_it_be(:user) { create(:user) }
    let_it_be(:question) { create(:question, title: "Book of the year", publish_day: 3) }
    let_it_be(:new_question) { create(:question, title: "Song of the year", publish_day: 4) }
    let_it_be(:reply) { create(:reply, question:, user: create(:user, name: "Bob"), body: "<p>War and Peace</p>") }

    let(:mail) { described_class.with(user:).missed([reply.id], [new_question.id]) }

    specify do
      expect(mail.to).to eq([user.email])
      expect(mail.subject).to eq("#{AppConfig.app_name}: what you missed")
      expect(mail.html_part.body.decoded).to include("Day 4: Song of the year", "Day 3: Book of the year", "War and Peace", "/questions/#{question.id}", "/questions/#{new_question.id}")
      expect(mail.text_part.body.decoded).to include("Song of the year", "Bob: War and Peace", "/questions/#{question.id}")
    end

    specify "nothing to send" do
      expect(described_class.with(user:).missed([], []).message).to be_a(ActionMailer::Base::NullMail)
    end
  end

  describe "#comments" do
    let_it_be(:user) { create(:user) }
    let_it_be(:question) { create(:question, title: "Book of the year", publish_day: 3) }
    let_it_be(:own_reply) { create(:reply, question:, user:) }
    let_it_be(:reply) { create(:reply, question:, user: create(:user, name: "Bob")) }
    let_it_be(:comment) { create(:comment, reply:, user: create(:user, name: "Carol"), body: "<p>Great choice</p>") }
    let_it_be(:own_comment) { create(:comment, reply: own_reply, user: create(:user, name: "Dave"), body: "<p>Me too</p>") }

    let(:mail) { described_class.with(user:).comments([comment.id, own_comment.id]) }

    specify do
      expect(mail.to).to eq([user.email])
      expect(mail.subject).to eq("#{AppConfig.app_name}: 2 new comments")
      expect(mail.html_part.body.decoded).to include("Bob’s answer to day 3: Book of the year", "Your answer to day 3: Book of the year", "Great choice", "Me too", "/questions/#{question.id}#reply_#{reply.id}")
      expect(mail.text_part.body.decoded).to include("Carol: Great choice", "Dave: Me too", "/questions/#{question.id}#reply_#{own_reply.id}")
    end

    specify "nothing to send" do
      expect(described_class.with(user:).comments([]).message).to be_a(ActionMailer::Base::NullMail)
    end
  end
end
