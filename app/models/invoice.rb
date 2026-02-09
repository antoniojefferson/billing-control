class Invoice < ApplicationRecord
  belongs_to :client

  has_many :payment_attempts, dependent: :destroy

  enum :status, { pending: 0, processing: 1, success: 2, failure: 3 }

  validates :billing_month, presence: true
  validates :client_id, uniqueness: { scope: :billing_month }
end
