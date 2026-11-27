require "rails_helper"

describe ApplicationController do
  context "UI locale" do
    controller do
      skip_authentication

      def index
        render plain: I18n.locale
      end
    end

    around { |ex| AppConfig.with(ui_locales: %w[en de], &ex) }

    it "uses the default UI locale" do
      get :index

      expect(response.body).to eq("en")
    end

    it "uses a supported language from Accept-Language" do
      request.headers["Accept-Language"] = "de-DE"

      get :index

      expect(response.body).to eq("de")
    end

    it "uses the user settings" do
      user = create(:user, ui_settings: {ui_locale: "de"})
      cookies.signed[:session_token] = user.auth_token

      get :index

      expect(response.body).to eq("de")
    end
  end

  context "Personalized" do
    controller do
      skip_authentication

      def index
        render json: {content_locale: current_ui.content_locale, week_start: current_ui.week_start}
      end
    end

    def preferences = response.parsed_body.symbolize_keys

    it "uses the defaults without Accept-Language" do
      get :index

      expect(preferences).to eq(content_locale: AppConfig.default_content_locale, week_start: 1)
    end

    it "uses the first supported language for content and its region for the week start" do
      request.headers["Accept-Language"] = "ko-KR,es-MX;q=0.9"

      get :index

      expect(preferences).to eq(content_locale: "es", week_start: 0)
    end

    it "uses the first language when none is supported" do
      request.headers["Accept-Language"] = "ar-EG,ko;q=0.9"

      get :index

      expect(preferences).to eq(content_locale: AppConfig.default_content_locale, week_start: 6)
    end

    it "uses the region of the language tag" do
      request.headers["Accept-Language"] = "en-GB"

      get :index

      expect(preferences).to eq(content_locale: "en", week_start: 1)
    end

    context "when authenticated" do
      let(:user) { create(:user, ui_settings: {content_locale: "de"}) }

      before { cookies.signed[:session_token] = user.auth_token }

      it "uses the user settings" do
        request.headers["Accept-Language"] = "es-MX"

        get :index

        expect(preferences).to eq(content_locale: "de", week_start: 0)
      end
    end
  end
end
