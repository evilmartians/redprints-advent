require "rails_helper"

describe "/people/mentions" do
  describe "GET /" do
    let(:headers) { {} }

    let(:request) { get people_mentions_path, headers: }

    specify do
      is_expected.to have_http_status(:ok)
      expect(response.headers["Cache-Control"]).to include("private", "max-age=300")
    end

    context "when the browser has a cached list" do
      before do
        get people_mentions_path
        headers["If-None-Match"] = response.etag
      end

      specify do
        is_expected.to have_http_status(:not_modified)
      end

      specify "when a user changes" do
        create(:user)

        is_expected.to have_http_status(:ok)
      end
    end
  end
end
