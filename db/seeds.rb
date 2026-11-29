# Demo data for development: bin/rails db:seed (or db:reset).
# It uses images from spec/fixtures/images.

def fixture_file(name) = Rails.root.join("spec/fixtures/images", name).open

if Question.exists?
  warn "The database has data already, skip seeds. Run `bin/rails db:seed:replant` to start from scratch."
  return
end

year = Date.current.year

# Users
# Sign in with the developer login (any of the emails); Carol is an admin (/admin)
alice = User.create!(name: "Alice Smith", email: "alice@example.com")
alice.avatar.attach(io: fixture_file("alien.jpeg"), filename: "alien.jpeg")
bob = User.create!(name: "Bob Cat", email: "bob@example.com")
bob.avatar.attach(io: fixture_file("cat.jpeg"), filename: "cat.jpeg")
carol = User.create!(name: "Carol Martian", email: "carol@example.com", admin: true)

# Questions (with Spanish translations, see AppConfig.content_locales).
# They are active (published) at once, so that the calendar shows them before their days.
def translation(locale, **fields) = Translation.new(locale:, fields:)

day_1_question = Question.create!(
  title: "First pic of the year",
  body: "<p>Share your <strong>first photo</strong> of #{year}, and a few words about it.</p>",
  publish_date: Date.new(year, 12, 1),
  active: true,
  translations: [
    translation("es", title: "La primera foto del año", body: "<p>Comparte tu <strong>primera foto</strong> de #{year} y unas palabras sobre ella.</p>")
  ]
)
day_1_question.cover.attach(io: fixture_file("1.jpeg"), filename: "1.jpeg")

day_2_question = Question.create!(
  title: "Museumiality",
  body: "<p>What interesting museum or exhibition did you visit this year? Tell us:</p><ul><li>what it is and where,</li><li>why everyone should see it.</li></ul>",
  publish_date: Date.new(year, 12, 9),
  active: true,
  translations: [
    translation("es", title: "Museos", body: "<p>¿Qué museo o exposición interesante visitaste este año? Cuéntanos:</p><ul><li>qué es y dónde está,</li><li>por qué todos deberían verlo.</li></ul>")
  ]
)
day_2_question.cover.attach(io: fixture_file("2.jpeg"), filename: "2.jpeg")

day_3_question = Question.create!(
  title: "Code theme",
  body: "<p>Which color theme did you use in your editor most of the time this year? Need ideas? Look at <a href=\"https://vscodethemes.com\">vscodethemes.com</a>.</p>",
  publish_date: Date.new(year, 12, 15),
  active: true
)
day_3_question.cover.attach(io: fixture_file("3.jpeg"), filename: "3.jpeg")

# Replies
alice_reply = Reply.create!(
  body: "<p>Here is my first photo: breakfast on January 1st!</p><p>🍳</p>",
  question: day_1_question,
  user: alice
)

bob_reply = Reply.create!(
  body: "I visited the <strong>Hermitage</strong>, highly recommend it",
  question: day_2_question,
  user: bob
)

Reply.create!(
  body: "I have a tradition: I take no photos on the first day of the year 😁",
  question: day_1_question,
  user: carol
)

# Comments in other languages (the "Translate" button shows them in the reader's language)
Comment.create!(
  body: "<p>¡Qué buena pinta! Yo empecé el año con churros y chocolate 🍫</p>",
  original_locale: "es",
  reply: alice_reply,
  user: bob
)

Comment.create!(
  body: "<p>Эрмитаж — мой любимый музей! Обязательно загляните в зал импрессионистов.</p>",
  original_locale: "ru",
  reply: bob_reply,
  user: carol
)
