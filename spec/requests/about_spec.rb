require "rails_helper"

describe "/about" do
  describe "GET /" do
    let(:request) { get "/about" }

    specify do
      is_expected.to have_http_status(:ok)
    end

    context "in a locale without its own page" do
      let(:user) { create(:user, ui_settings: {ui_locale: "es"}) }

      specify do
        is_expected.to have_http_status(:ok)
      end
    end

    context "as a guest", :noauth do
      specify do
        is_expected.to have_http_status(:ok)
      end
    end
  end
end
