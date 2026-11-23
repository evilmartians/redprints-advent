require "rails_helper"

describe ApplicationMailer do
  describe "#check" do
    let(:mail) { described_class.check("test@example.com", "Hello") }

    specify "inlines email.css into style attributes" do
      mail.deliver_now

      html = ActionMailer::Base.deliveries.last.html_part.body.decoded
      page = Nokogiri::HTML(html)

      expect(page.at_css("a[href]")["style"]).to include("background-color: #005a5b")
      expect(page.at_css("p")["style"]).to include("color: #005a5b")
      expect(page.css("[class]")).to be_empty
    end

    specify "uses the sender from MailerConfig" do
      expect(mail.from).to eq([MailerConfig.from])
    end
  end
end
