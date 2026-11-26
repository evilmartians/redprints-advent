FactoryBot.define do
  trait :notifiable do
    transient do
      via { nil }
    end

    after(:deliver) do |record, evaluator|
      (evaluator.via || "#{record.class.name}Notifier".constantize).with(record:).deliver
    end
  end
end
