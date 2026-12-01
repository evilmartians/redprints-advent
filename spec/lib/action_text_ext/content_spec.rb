require "rails_helper"

describe ActionTextExt::Content do
  describe "#to_text_excerpt" do
    let_it_be(:bob) { create(:user, name: "Bob Cat") }

    it "shows a mention by its stored text, without loading the user" do
      body = ActionText::Content.new(%(<p>Hi <action-text-attachment sgid="#{bob.attachable_sgid}" content-type="#{User::MENTION_CONTENT_TYPE}" content="&lt;span class=&quot;mention&quot;&gt;@Bob Cat&lt;/span&gt;"></action-text-attachment>, look!</p>))

      queries = []
      excerpt = ActiveSupport::Notifications.subscribed(->(*, payload) { queries << payload[:sql] }, "sql.active_record") do
        body.to_text_excerpt(length: 140)
      end

      expect(excerpt).to eq("Hi @Bob Cat, look!")
      expect(queries).to be_empty
    end

    it "truncates the text" do
      body = ActionText::Content.new("<p>#{"word " * 50}</p>")

      expect(body.to_text_excerpt(length: 20)).to eq("word word word wo...")
    end

    it "takes the content of a rich text record" do
      comment = create(:comment, body: "<p>Same here</p>")

      expect(comment.body.body.to_text_excerpt(length: 140)).to eq("Same here")
    end
  end
end
