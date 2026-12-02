require "system_helper"
require_relative "support/be_axe_clean"

describe "/dev/lookbook/preview", type: :system do
  previews = %w[
    questions/question/states
    questions/calendar/states
    profiles/profile/states
    replies/reply/states
    notifications/list/states
    layouts/header/states
    comments/comments/states
    reactions/reactions/open_picker
    replies/new/states
    core/form/invalid
  ]

  previews.product(%w[light dark]).each do |path, theme|
    specify "#{path} (#{theme})" do
      visit "/dev/lookbook/preview/#{path}?_display=#{CGI.escape({theme:}.to_json)}"
      expect(page).to have_css("html[data-theme='#{theme}']")

      expect(page).to be_axe_clean.within("main").excluding("main > div > h6")
    end
  end
end
