FactoryBot.define do
  factory :invoice do
    association :client
    billing_month { Date.today }
    status { 1 }
    amount_cents { 1000 }
    last_error { nil }
  end
end
