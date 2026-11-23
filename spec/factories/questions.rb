FactoryBot.define do
  sequence(:day) { (it % 31) + 1 }

  factory :question do
    title { Faker::Company.catch_phrase }
    body { "<p>#{Faker::Lorem.paragraph(sentence_count: 2)}</p>" }
    publish_date { "#{AppConfig.advent_year}-12-#{publish_day}" }
    active { true }

    transient do
      publish_day { generate(:day) }
    end
  end
end
