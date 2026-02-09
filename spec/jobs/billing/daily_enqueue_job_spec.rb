require 'rails_helper'

RSpec.describe Billing::DailyEnqueueJob, type: :job do
  include ActiveJob::TestHelper
  include ActiveSupport::Testing::TimeHelpers

  around do |example|
    begin
      travel_to Date.new(2025, 1, 8) do
        example.run
      end
    rescue Exception
      warn "[spec hook] travel_to failed: #{e.class}: #{e.message}\n#{e.backtrace.first(10).join('\n')}"
      Rails.logger.error("[spec hook] travel_to failed: #{e.class}: #{e.message}\n#{e.backtrace.first(10).join('\n')}") if defined?(Rails) && Rails.respond_to?(:logger)
      example.run
    end
  end

  before do
    clear_enqueued_jobs
    clear_performed_jobs
    stub_fake_payment_strategies
  end

  it 'enqueues ChargeClientJob for active clients without success/failure invoice for the billing month' do
    billing_month = Date.current.beginning_of_month
    c1 = Client.create!(
      name: FFaker::NameBR.name,
      due_day: 8,
      payment_method_key: 'bank_slip',
      payment_method_settings: {
        'cpf_cnpj' => FFaker::IdentificationBR.pretty_cpf
      }, active: true)
    c2 = Client.create!(
      name: FFaker::NameBR.name,
      due_day: 8,
      payment_method_key: 'bank_slip',
      payment_method_settings: {
        'cpf_cnpj' => FFaker::IdentificationBR.pretty_cpf
      }, active: true)
    Invoice.create!(client: c2, billing_month: billing_month, status: :pending)

    c3 = Client.create!(
      name: FFaker::NameBR.name,
      due_day: 8,
      payment_method_key: 'bank_slip',
      payment_method_settings: {
        'cpf_cnpj' => FFaker::IdentificationBR.pretty_cpf
      }, active: true)
    Invoice.create!(client: c3, billing_month: billing_month, status: :success)

    Client.create!(
      name: FFaker::NameBR.name,
      due_day: 8,
      payment_method_key: 'bank_slip',
      payment_method_settings: {
        'cpf_cnpj' => FFaker::IdentificationBR.pretty_cpf
      }, active: false)

    expect {
      described_class.perform_now(Date.current)
    }.to have_enqueued_job(Billing::ChargeClientJob).with(c1.id, Date.current)
     .and have_enqueued_job(Billing::ChargeClientJob).with(c2.id, Date.current)
     .and have_enqueued_job(Billing::ChargeClientJob).exactly(2).times
  end

  context 'se você alterar o job para respeitar strategy.next_due_date (ex: só enfileirar quem vence hoje)' do
    it 'enqueues only clients where strategy.next_due_date == reference_date' do
      c_today = Client.create!(
        name: FFaker::NameBR.name,
        due_day: 1,
        payment_method_key: 'credit_card',
        payment_method_settings: {
          'holder_name'=> FFaker::NameBR.name,
          'last4'=> 3245,
          'card_flag'=> 'master_card',
          'due_day'=> 8
        }, active: true)
      Client.create!(
        name: FFaker::NameBR.name,
        due_day: 1,
        payment_method_key: 'credit_card',
        payment_method_settings: {
          'holder_name'=> FFaker::NameBR.name,
          'last4'=> 3245,
          'card_flag'=> 'master_card',
          'due_day'=> 10
        }, active: true)

      allow_any_instance_of(Client).to receive(:payment_strategy_class) do |instance|
        instance.payment_method_settings || {}
        klass = Class.new do
          def initialize(settings) @s = settings; end
          def next_due_date(_client, reference_date)
            d = (@s['due_day'] || _client.due_day).to_i.clamp(1, 28)
            Date.new(reference_date.year, reference_date.month, d)
          end
        end
        klass.new(instance.payment_method_settings || {})
      end

      expect {
        described_class.perform_now(Date.current)
      }.to have_enqueued_job(Billing::ChargeClientJob).with(c_today.id, Date.current)
       .and have_enqueued_job(Billing::ChargeClientJob).exactly(2).times
    end
  end
end
