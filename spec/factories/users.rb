FactoryBot.define do
  factory :user do
    email { Faker::Internet.unique.email }
    name { Faker::Name.name }
    sequence(:nickname) { "user_#{it}" }

    trait :with_avatar do
      avatar { Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/images/pixel.jpeg"), "image/jpeg") }
    end
  end
end
