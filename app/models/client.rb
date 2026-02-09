class Client < ApplicationRecord
  has_many :invoices, dependent: :destroy

  validates :name, :payment_method_key, presence: true
  validates :due_day, inclusion: { in: 1..31 }

  validate :validate_payment_settings

  scope :actives, -> { where(active: true) }

  def payment_strategy_class
    PaymentMethods::Registry.find(payment_method_key)
  rescue => e
    errors.add(:payment_method_key, e.message)
    nil
  end

  def invoiced?
    [ 'success', 'failure' ].include?(invoices&.last&.status)
  end

  def self.unprocessed_invoice(billing_month)
    where.not(
      id: Invoice.where(
        billing_month: billing_month,
        status: [
          Invoice.statuses[:success],
          Invoice.statuses[:failure]
        ]
      ).select(:client_id)
    )
  end

  private

  def validate_payment_settings
    return if payment_method_key.blank?

    klass = payment_strategy_class
    return if klass.nil?

    begin
      klass.validate_settings!(payment_method_settings || {})
    rescue => e
      errors.add(:payment_method_settings, e.message)
    end
  end
end
