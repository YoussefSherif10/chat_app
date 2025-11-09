FactoryBot.define do
  factory :message do
    association :chat
    sequence(:number) { |n| n }
    body { "Hello world" }
  end
end
