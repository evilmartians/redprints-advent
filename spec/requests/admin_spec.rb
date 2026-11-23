require "rails_helper"

describe "/admin" do
  describe "GET /" do
    let(:request) { get "/admin" }

    it "is not found for regular users" do
      is_expected.to have_http_status(:not_found)
    end

    context "when admin" do
      let(:user) { create(:user, admin: true) }

      it "is available" do
        is_expected.to have_http_status(:redirect)
        follow_redirect!
        expect(response).to have_http_status(:ok)
      end
    end

    it "is not found when not authenticated", :noauth do
      is_expected.to have_http_status(:not_found)
    end
  end
end

describe "/dev/jobs" do
  describe "GET /" do
    let(:request) { get "/dev/jobs" }

    it "is not found for regular users" do
      is_expected.to have_http_status(:not_found)
    end

    context "when admin" do
      let(:user) { create(:user, admin: true) }

      it "is available" do
        is_expected.to have_http_status(:ok).or have_http_status(:redirect)
      end
    end
  end
end
