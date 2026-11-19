require "rails_helper"

describe ApplicationController do
  context "Personalized" do
    controller do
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
  end
end
