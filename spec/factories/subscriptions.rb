FactoryBot.define do
  factory :subscription, class: "Reply::Subscription" do
    reply
    user
  end
end
