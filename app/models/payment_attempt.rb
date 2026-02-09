class PaymentAttempt < ApplicationRecord
  belongs_to :invoice

  enum :status, { processing: 0, success: 1, failure: 2 }
end
