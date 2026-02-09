require 'rails_helper'

RSpec.describe PaymentMethods::BankSlip do
  it_behaves_like 'payment method strategy', described_class

  it 'validate cpf_cnpj' do
    expect { described_class.validate_settings!({}) }
      .to raise_error("cpf_cnpj => #{I18n.t('payment_methods.bank_slip.errors.cpf_cnpj.required')}")
  end

  describe '.enabled?' do
    around do |example|
      original = ENV['BANK_SLIP_ENABLED']
      example.run
      ENV['BANK_SLIP_ENABLED'] = original
    end

    it 'returns true if BANK_SLIP_ENABLED is "true"' do
      ENV['BANK_SLIP_ENABLED'] = 'true'
      expect(described_class.enabled?).to be_truthy
    end

    it 'returns false if BANK_SLIP_ENABLED is "false"' do
      ENV['BANK_SLIP_ENABLED'] = 'false'
      expect(described_class.enabled?).to be_falsey
    end

    it 'returns false if BANK_SLIP_ENABLED is not set' do
      ENV.delete('BANK_SLIP_ENABLED')
      expect(described_class.enabled?).to be_falsey
    end

    it 'is case-insensitive' do
      ENV['BANK_SLIP_ENABLED'] = 'TrUe'
      expect(described_class.enabled?).to be_truthy
    end
  end
end
