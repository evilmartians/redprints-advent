FactoryBot.define do
  factory :comment do
    reply
    user
    body { Faker::Lorem.sentence }
  end
end
