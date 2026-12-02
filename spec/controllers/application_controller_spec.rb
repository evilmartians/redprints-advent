require "rails_helper"

describe ApplicationController do
  context "LLM errors" do
    controller do
      def index
        raise RubyLLM::ServiceUnavailableError, "Overloaded"
      end
    end

    let(:user) { create(:user) }

    before { cookies.signed[:session_token] = user.auth_token }

    it "redirects back with an alert" do
      request.headers["Referer"] = "http://test.host/questions/1"

      get :index

      expect(response).to redirect_to("http://test.host/questions/1")
      expect(flash[:alert]).to eq(I18n.t("errors.llm_unavailable"))
    end

    it "updates the flash with a Turbo Stream" do
      get :index, format: :turbo_stream

      expect(response).to have_http_status(:service_unavailable)
      expect(response.media_type).to eq("text/vnd.turbo-stream.html")
    end
  end

  context "UI locale" do
    controller do
      skip_authentication

      def index
        render plain: I18n.locale
      end
    end

    it "uses the default UI locale" do
      get :index

      expect(response.body).to eq("en")
    end

    it "uses a supported language from Accept-Language" do
      request.headers["Accept-Language"] = "ru-RU"

      get :index

      expect(response.body).to eq("ru")
    end

    it "uses the user settings" do
      user = create(:user, ui_settings: {ui_locale: "es"})
      cookies.signed[:session_token] = user.auth_token

      get :index

      expect(response.body).to eq("es")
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

      expect(preferences).to eq(content_locale: "en", week_start: 1)
    end

    it "uses the first supported language for content and its region for the week start" do
      request.headers["Accept-Language"] = "ko-KR,es-MX;q=0.9"

      get :index

      expect(preferences).to eq(content_locale: "es", week_start: 0)
    end

    it "uses the first language when none is supported" do
      request.headers["Accept-Language"] = "ar-EG,ko;q=0.9"

      get :index

      expect(preferences).to eq(content_locale: "en", week_start: 6)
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

  context "time zone" do
    controller do
      skip_authentication

      def index
        render plain: Time.zone.tzinfo.name
      end
    end

    around { |ex| AppConfig.with(time_zone: "Europe/Berlin", &ex) }

    it "uses the app time zone" do
      get :index

      expect(response.body).to eq("Europe/Berlin")
    end

    it "uses the browser time zone from the cookie" do
      cookies[:time_zone] = "Asia/Tokyo"

      get :index

      expect(response.body).to eq("Asia/Tokyo")
    end

    it "ignores an unknown time zone in the cookie" do
      cookies[:time_zone] = "Mars/Olympus"

      get :index

      expect(response.body).to eq("Europe/Berlin")
    end

    it "prefers the time zone of the user settings" do
      user = create(:user, ui_settings: {time_zone: "America/New_York"})
      cookies.signed[:session_token] = user.auth_token
      cookies[:time_zone] = "Asia/Tokyo"

      get :index

      expect(response.body).to eq("America/New_York")
    end
  end
end
