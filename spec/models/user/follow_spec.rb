require "rails_helper"

describe User::Follow do
  let_it_be(:user) { create(:user) }

  describe "validations" do
    specify "can't follow yourself" do
      follow = user.follows.build(followee: user)

      expect(follow).not_to be_valid
      expect(follow.errors).to include(:followee_id)
    end
  end
end
