require "rails_helper"

describe "/_pretend_" do
  let(:user) { create(:user, admin: true) }
  let_it_be(:alien) { create(:user, name: "Alien") }

  let(:params) { {id: alien.signed_id(purpose: :impersonate)} }
  let(:request) { get "/_pretend_", params: }

  describe "GET /" do
    specify do
      is_expected.to redirect_to("/")

      get "/"
      expect(response.body).to include("You are viewing the app as Alien")
      expect(response.body).to include('title="Alien"')
    end

    specify "?id=" do
      request
      params[:id] = nil

      get("/_pretend_", params:)
      expect(response).to redirect_to("/")

      get "/"
      expect(response.body).not_to include("You are viewing the app as")
      expect(response.body).to include("title=\"#{user.name}\"")
    end

    specify "?id=invalid" do
      params[:id] = "invalid"

      is_expected.to have_http_status(:not_found)
    end

    context "when not admin" do
      let(:user) { create(:user) }

      specify do
        is_expected.to have_http_status(:not_found)
      end
    end

    context "when impersonating" do
      before { request }

      specify "admin pages use the real user" do
        get "/admin/resources/users"

        expect(response).to have_http_status(:ok)
      end
    end
  end
end
