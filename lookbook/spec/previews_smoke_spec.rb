require "rails_helper"

describe "/dev/lookbook/preview", :noauth, type: :request do
  Lookbook.previews.each do |preview|
    preview.scenarios.each do |scenario|
      describe "GET /#{scenario.lookup_path}" do
        let(:request) { get "/dev/lookbook/preview/#{scenario.lookup_path}" }

        specify do
          is_expected.to have_http_status(:ok)
        end
      end
    end
  end
end
