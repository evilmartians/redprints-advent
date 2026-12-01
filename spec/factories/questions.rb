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

    trait :with_cover do
      cover { Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/images/#{cover_path}"), "image/jpeg") }

      transient do
        cover_path { "pixel.jpeg" }
      end
    end
  end
end
