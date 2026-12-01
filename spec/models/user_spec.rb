require "rails_helper"

describe User do
  describe "#email" do
    it "normalizes email" do
      user = create(:user, email: " Alice@Example.COM ")

      expect(user.email).to eq("alice@example.com")
    end
  end

  describe "#nickname" do
    specify "comes from the email by default" do
      user = create(:user, email: "Carol.Martian@example.com", nickname: nil)

      expect(user.nickname).to eq("carol_martian")
    end

    specify "takes a suggestion and cleans it up" do
      user = create(:user, nickname: "Carol-Martian!")

      expect(user.nickname).to eq("carol-martian")
    end

    specify "adds a number when the nickname is taken" do
      create(:user, nickname: "carol")

      expect(create(:user, nickname: "carol").nickname).to match(/\Acarol\d{4}\z/)
    end

    specify "must have only letters, digits, underscores, and hyphens" do
      user = create(:user)

      expect(user.update(nickname: "carol martian")).to be(false)
      expect(user.errors).to include(:nickname)
    end

    specify "must be unique" do
      create(:user, nickname: "carol")
      user = create(:user)

      expect(user.update(nickname: "Carol")).to be(false)
      expect(user.errors).to include(:nickname)
    end
  end

  describe "#destroy" do
    it "deletes the notifications about the user's reactions" do
      user = create(:user)
      deliver(:reaction, reactable: create(:reply), user:)

      expect { user.destroy! }.to change(Noticed::Notification, :count).to(0)
    end
  end
end
