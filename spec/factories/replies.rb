FactoryBot.define do
  factory :reply do
    question
    user
    body { Faker::Lorem.paragraph(sentence_count: 2) }

    notifiable
  end
end
