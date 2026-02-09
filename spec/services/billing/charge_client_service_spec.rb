require "rails_helper"

RSpec.describe Billing::ChargeClientService, type: :service do
  include ActiveJob::TestHelper
  include ActiveSupport::Testing::TimeHelpers

  let(:today) { Date.today }
  let(:billing_month) { today.beginning_of_month }

  before do
    clear_enqueued_jobs
    clear_performed_jobs
    stub_fake_payment_strategies
  end

  def prepare_client(attrs = {})
    defaults = {
      name: FFaker::NameBR.name,
      due_day: today.day,
      payment_method_key: 'bank_slip',
      payment_method_settings: { 'cpf_cnpj' => FFaker::IdentificationBR.pretty_cpf },
      active: true
    }
    Client.create!(defaults.merge(attrs))
  end

  context 'when due_date != reference_date' do
    it 'does not create an invoice or attempt to collect payment' do
      client = prepare_client(due_day: 1)
      described_class.call(client: client, reference_date: today)
      expect(Invoice.count).to eq(0)
      expect(PaymentAttempt.count).to eq(0)
      expect(enqueued_jobs).to be_empty
    end
  end

  context 'when invoice already exists with success' do
    it "doesn't try to charge again" do
      client = prepare_client
      Invoice.create!(client: client, billing_month: billing_month, status: :success)
      described_class.call(client: client, reference_date: today)
      expect(client.invoices&.last.reload.status).to eq('success')
      expect(PaymentAttempt.count).to eq(0)
      expect(enqueued_jobs).to be_empty
    end
  end

  context 'when strategy exists and charge! succeed' do
    it 'creates invoice, records payment_attempt and marks invoice as success' do
      client = Client.create!({
        name: FFaker::NameBR.name,
        due_day: today.day,
        payment_method_key: 'credit_card',
        payment_method_settings: {
          'holder_name' => FFaker::NameBR.first_name,
          'last4' => '2314',
          'card_flag' => 'master_card',
          'due_day' => today.day
        },
        active: true
      })

      strategy = double('strategy', key: 'credit_card')
      allow(client).to receive(:payment_strategy_class).and_return(strategy)
      allow(strategy).to receive(:next_due_date).and_return(today)
      expect(strategy).to receive(:charge!).with(kind_of(Invoice)).and_return(:ok)

      described_class.call(client: client, reference_date: today)

      inv = Invoice.find_by(client: client, billing_month: billing_month)
      expect(inv).to be_present
      expect(inv.status).to eq('success')
      pa = inv.payment_attempts.order(:attempt_number).last
      expect(pa).to be_present
      expect(pa.status).to eq('success')
      expect(enqueued_jobs).to be_empty
    end
  end

  context 'when strategy charge! throws error (gateway down)' do
    it 'logs attempt failure and requeue with backoff while attempt_number < MAX_ATTEMPTS' do
      client = prepare_client
      strategy = double('strategy', key: 'bank_slip')
      allow(client).to receive(:payment_strategy_class).and_return(strategy)
      allow(strategy).to receive(:next_due_date).and_return(today)
      allow(strategy).to receive(:charge!).and_raise(StandardError.new('gateway down'))

      described_class.call(client: client, reference_date: today)

      inv = Invoice.find_by(client: client, billing_month: billing_month)
      expect(inv).to be_present
      expect(inv.status).to eq('processing')
      pa = inv.payment_attempts.order(:attempt_number).last
      expect(pa.attempt_number).to eq(1)
      expect(pa.status).to eq('failure')
      expect(pa.error_message).to match(/gateway down/i)

      expect(enqueued_jobs.size).to eq(1)
      enq = enqueued_jobs.last
      expect(enq[:job]).to eq(Billing::ChargeClientJob)

      deserialized_args = ActiveJob::Arguments.deserialize(enq[:args])
      expect(deserialized_args).to include(client.id, today)

      expect(enq[:at]).to be_present
    end
  end

  context 'when payment strategy is disabled via ENV' do
    around do |example|
      original = ENV['CREDIT_CARD_ENABLED']
      ENV['CREDIT_CARD_ENABLED'] = 'false'
      example.run
      ENV['CREDIT_CARD_ENABLED'] = original
    end

    it 'logs an error and requeues the attempt' do
      client = Client.create!(
        name: FFaker::NameBR.name,
        due_day: today.day,
        payment_method_key: 'credit_card',
        payment_method_settings: {
          'holder_name' => FFaker::NameBR.first_name,
          'last4' => '2314',
          'card_flag' => 'master_card',
          'due_day' => today.day
        },
        active: true
      )

      allow(client).to receive(:payment_strategy_class).and_return(nil)

      described_class.call(client: client, reference_date: today)

      invoice = Invoice.find_by(client: client, billing_month: billing_month)
      expect(invoice).to be_present
      expect(invoice.status).to eq('processing')

      attempt = invoice.payment_attempts.order(:attempt_number).last
      expect(attempt.status).to eq('failure')
      expect(attempt.error_message).to match(/Payment strategy not found/i)

      expect(enqueued_jobs.size).to eq(1)
      expect(enqueued_jobs.last[:job]).to eq(Billing::ChargeClientJob)
    end
  end

  context 'when it reached MAX_ATTEMPTS' do
    it 'marks invoice as failure and does not requeue' do
      client = prepare_client
      inv = Invoice.create!(client: client, billing_month: billing_month, status: :pending)
      (1..Billing::ChargeClientService::MAX_ATTEMPTS).each do |n|
        inv.payment_attempts.create!(attempt_number: n, status: :failure, error_message: "err#{n}", performed_at: Time.current - n.hours)
      end

      strategy = double('strategy', key: 'bank_slip')
      allow(client).to receive(:payment_strategy_class).and_return(strategy)
      allow(strategy).to receive(:next_due_date).and_return(today)
      allow(strategy).to receive(:charge!).and_raise(StandardError.new("still down"))

      described_class.call(client: client, reference_date: today)

      inv.reload
      expect(inv.status).to eq('failure')
      expect(enqueued_jobs).to be_empty
    end
  end
end
