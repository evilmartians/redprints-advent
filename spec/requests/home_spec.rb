require "rails_helper"

describe "Home page" do
  it "renders the layout with scoped styles" do
    get root_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Coming soon")
  end
end
