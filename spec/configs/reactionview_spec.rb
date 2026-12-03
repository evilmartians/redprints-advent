require "rails_helper"

describe ReActionView do
  describe ".config" do
    it "scopes Action View tag helpers in templates without slots" do
      source = '<style scoped>@layer components { .day { color: red; } }</style><%= link_to "Hi", "/", class: "day" %>'
      template = ActionView::Template.new(source, Rails.root.join("app/views/test/_sample.html.erb").to_s, ReActionView::Template::Handlers::ERB.new, format: :html, locals: [])

      compiled = ReActionView::Template::Handlers::ERB.new.call(template, source)

      expect(compiled).to include("<a class=\"day\" href=\"/\" data-herb-scope-")
      expect(compiled).not_to include("<!--herb-region:")
    end
  end
end
