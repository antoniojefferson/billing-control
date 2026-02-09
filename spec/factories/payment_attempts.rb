FactoryBot.define do
  factory :payment_attempt do
    association :invoice
    attempt_number { 1 }
    status { 1 }
    error_message { nil }
    performed_at { Time.now }
  end
end
