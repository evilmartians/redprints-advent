FactoryBot.define do
  factory :comment do
    reply
    user
    body { Faker::Lorem.sentence }

    notifiable
  end
end
