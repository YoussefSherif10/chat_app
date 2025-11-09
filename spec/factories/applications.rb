FactoryBot.define do
  factory :application do
    sequence(:name) { |n| "App #{n}" }
    sequence(:token) { |n| "token_#{n}" }
    chats_count { 0 }
  end
end
