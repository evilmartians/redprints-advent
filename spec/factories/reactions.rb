FactoryBot.define do
  factory :reaction do
    user
    reactable factory: :reply
    kind { "like" }

    notifiable
  end
end
