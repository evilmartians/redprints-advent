FactoryBot.define do
  sequence(:day) { (it % 31) + 1 }

  factory :question do
    title { Faker::Company.catch_phrase }
    body { Faker::Lorem.paragraph(sentence_count: 2) }
    publish_date { "#{Date.current.year}-12-#{publish_day}" }

    transient do
      publish_day { generate(:day) }
    end
  end
end
