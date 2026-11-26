require "rails_helper"

describe "/people/@:nickname/follow" do
  let_it_be(:person) { create(:user, nickname: "bob") }

  describe "POST /" do
    let(:request) { post person_follow_path("bob") }

    specify do
      expect { request }.to change(user.followees, :count).by(1)
      is_expected.to redirect_to("/people/@bob")
    end

    specify "when already following" do
      user.follows.create!(followee: person)

      expect { request }.not_to change(User::Follow, :count)
      is_expected.to redirect_to("/people/@bob")
    end

    specify "yourself" do
      post person_follow_path(user.nickname)

      expect(response).to have_http_status(:unprocessable_content)
      expect(user.followees).to be_empty
    end

    specify "unknown nickname" do
      post person_follow_path("nobody")

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "DELETE /" do
    let(:request) { delete person_follow_path("bob") }

    specify do
      user.follows.create!(followee: person)

      expect { request }.to change(user.followees, :count).by(-1)
      is_expected.to have_http_status(:see_other)
    end

    specify "back to the profile settings" do
      user.follows.create!(followee: person)

      delete person_follow_path("bob"), headers: {"HTTP_REFERER" => "http://example.org/profile/edit"}

      expect(response).to redirect_to("/profile/edit")
    end
  end
end
