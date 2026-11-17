require "rails_helper"

describe "Admin panel" do
  it "is not found when not authenticated" do
    get "/admin"

    expect(response).to have_http_status(:not_found)
  end
end
