require "system_helper"

describe "Feed" do
  let_it_be(:user) { create(:user) }
  let_it_be(:question) { create(:question, title: "Tea or coffee?") }

  before { sign_in_as(user) }

  specify "opening the feed before anyone has replied" do
    visit root_path
    click_on "Feed"

    expect(page).to have_current_path(feed_path)
    expect(page).to have_text "No replies yet"
    expect(page).to have_no_link "Load earlier replies"
  end

  specify "reading full replies from active questions" do
    create(:reply, question: create(:question, active: false), body: "Hidden answer")
    create(:reply, question:, user:, body: "<p>My breakfast</p>#{embed_fixture("images/pixel.jpeg")}<p>With tea</p>")
    bob = create(:user, name: "Bob Cat")
    reply = create(:reply, question:, user: bob, body: "Café", original_locale: "es")
    reply.add_translated_field("body", "Coffee", "en")
    reply.save!

    visit feed_path

    expect(page).to have_no_text "Hidden answer"
    within(".feed") do
      expect(page).to have_link "Bob Cat", href: person_path(bob.nickname)
      expect(page).to have_link "Tea or coffee?", href: question_path(question)
      expect(page).to have_css(".content[data-fade=false] img")
      expect(page).to have_text "With tea"
      expect(page).to have_css("time", count: 2)
      expect(page).to have_no_button
      expect(page).to have_no_css(".reactions, .comments, .subscription")
      expect(page).to have_text "Coffee"
    end
  end

  specify "loading two more pages while newer replies arrive" do
    time = Time.zone.local(AppConfig.advent_year, 12, 1, 10, 0, 0, 123456)
    replies = Array.new(46) do |i|
      create(:reply, question:, created_at: time + Rational(i / 16, 1_000_000), body: "Answer #{i}")
    end

    visit feed_path
    expect(page).to have_css(".feed .reply", count: 15)
    earlier = find_link("Load earlier replies")[:href]
    create(:reply, question:, created_at: time + 1.minute, body: "New arrival")
    replies.last(2).each(&:destroy!)
    click_on "Load earlier replies"
    expect(page).to have_css(".feed .reply", count: 45)
    click_on "Load earlier replies"
    expect(page).to have_no_link "Load earlier replies"
    expect(all(".feed .content").map(&:text)).to eq(45.downto(0).map { "Answer #{it}" })

    all(".feed .person").last.click
    expect(page).to have_current_path(person_path(replies.first.user.nickname))
    expect(page).to have_css(".reply .content[data-fade=true]")
    expect(page).to have_no_css(".reply .person")

    visit earlier
    expect(page).to have_text "New arrival"
    expect(page).to have_css(".feed .reply", count: 15)
  end
end
