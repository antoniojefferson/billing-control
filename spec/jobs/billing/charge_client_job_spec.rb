require 'rails_helper'

RSpec.describe Billing::ChargeClientJob, type: :job do
  include ActiveJob::TestHelper

  before do
    clear_enqueued_jobs
    clear_performed_jobs
    stub_fake_payment_strategies
  end

  it 'delegates to Billing::ChargeClientService when client is active' do
    client = Client.create!(
      name: FFaker::NameBR.name,
      due_day: 8,
      payment_method_key: 'bank_slip',
      payment_method_settings: {
        'cpf_cnpj' => FFaker::IdentificationBR.pretty_cpf
      }, active: true)

    expect(Billing::ChargeClientService).to receive(:call).with(client: client, reference_date: Date.current)

    described_class.perform_now(client.id, Date.current)
  end

  it 'does nothing when client is missing or inactive' do
    expect {
      described_class.perform_now(99999, Date.current)
    }.not_to raise_error

    client = Client.create!(
    name: FFaker::NameBR.name,
    due_day: 8,
    payment_method_key: 'bank_slip',
    payment_method_settings: {
      'cpf_cnpj' => FFaker::IdentificationBR.pretty_cpf
    }, active: false)
    expect(Billing::ChargeClientService).not_to receive(:call)
    described_class.perform_now(client.id, Date.current)
  end

  it 'logs unexpected exceptions raised inside the job' do
    client = Client.create!(
      name: FFaker::NameBR.name,
      due_day: 8,
      payment_method_key: 'bank_slip',
      payment_method_settings: {
        'cpf_cnpj' => FFaker::IdentificationBR.pretty_cpf
      }, active: true)

    allow(Billing::ChargeClientService).to receive(:call).and_raise(StandardError.new('boom'))

    expect(Rails.logger).to receive(:error).with(/Unexpected error for client=#{client.id}/)

    expect {
      described_class.perform_now(client.id, Date.current)
    }.not_to raise_error
  end
end
