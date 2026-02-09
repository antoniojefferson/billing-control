require 'rails_helper'

RSpec.describe PaymentMethods::Pix do
  it_behaves_like 'payment method strategy', described_class

  it 'validate pix' do
    expect { described_class.validate_settings!({}) }
      .to raise_error("key_pix => #{I18n.t!('payment_methods.pix.errors.field.key_pix.required')}")
  end

  describe '.enabled?' do
    around do |example|
      original = ENV['PIX_ENABLED']
      example.run
      ENV['PIX_ENABLED'] = original
    end

    it 'returns true if PIX_ENABLED is "true"' do
      ENV['PIX_ENABLED'] = 'true'
      expect(described_class.enabled?).to be_truthy
    end

    it 'returns false if PIX_ENABLED is "false"' do
      ENV['PIX_ENABLED'] = 'false'
      expect(described_class.enabled?).to be_falsey
    end

    it 'returns false if PIX_ENABLED is not set' do
      ENV.delete('PIX_ENABLED')
      expect(described_class.enabled?).to be_falsey
    end

    it 'is case-insensitive' do
      ENV['PIX_ENABLED'] = 'TrUe'
      expect(described_class.enabled?).to be_truthy
    end
  end
end
