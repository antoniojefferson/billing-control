require 'rails_helper'

RSpec.describe PaymentMethods::CreditCard do
  it_behaves_like 'payment method strategy', described_class

  it 'validate holder_name, last4, card_flag and due_day' do
    expected_error_message = [
      "holder_name => #{I18n.t!('payment_methods.credit_card.errors.field.holder_name.required')}",
      "last4 => #{I18n.t!('payment_methods.credit_card.errors.field.last4.required')}",
      "card_flag => #{I18n.t!('payment_methods.credit_card.errors.field.card_flag.required')}",
      "due_day => #{I18n.t!('payment_methods.credit_card.errors.field.due_day.required')}",
      "due_day => #{I18n.t!('payment_methods.credit_card.errors.field.due_day.interval')}"
    ].join('|')
    expect { described_class.validate_settings!({}) }
      .to raise_error(expected_error_message)
  end

  describe '.enabled?' do
    around do |example|
      original = ENV['CREDIT_CARD_ENABLED']
      example.run
      ENV['CREDIT_CARD_ENABLED'] = original
    end

    it 'returns true if CREDIT_CARD_ENABLED is "true"' do
      ENV['CREDIT_CARD_ENABLED'] = 'true'
      expect(described_class.enabled?).to be_truthy
    end

    it 'returns false if CREDIT_CARD_ENABLED is "false"' do
      ENV['CREDIT_CARD_ENABLED'] = 'false'
      expect(described_class.enabled?).to be_falsey
    end

    it 'returns false if CREDIT_CARD_ENABLED is not set' do
      ENV.delete('CREDIT_CARD_ENABLED')
      expect(described_class.enabled?).to be_falsey
    end

    it 'is case-insensitive' do
      ENV['CREDIT_CARD_ENABLED'] = 'TrUe'
      expect(described_class.enabled?).to be_truthy
    end
  end
end
