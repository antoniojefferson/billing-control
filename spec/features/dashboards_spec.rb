require 'rails_helper'

RSpec.feature 'Dashboards', type: :feature do
  before do
    I18n.locale = :'en-US'
    stub_fake_payment_strategies
  end

  scenario 'User sees the panels and the initial message' do
    Client.create!(
      name: 'Acme Corp',
      due_day: 10,
      payment_method_key: 'bank_slip',
      payment_method_settings: {
        cpf_cnpj: '3245'
      },
      active: true
    )
    client = Client.create!(
      name: 'Acme Corp 1',
      due_day: 10,
      payment_method_key: 'bank_slip',
      payment_method_settings: {
        cpf_cnpj: '3245'
      },
      active: true
    )
    client1 = Client.create!(
      name: 'Acme Corp 2',
      due_day: 10,
      payment_method_key: 'bank_slip',
      payment_method_settings: {
        cpf_cnpj: '3245'
      },
      active: true
    )
    invoice = Invoice.create!(
      client: client,
      billing_month: Date.today,
      status: :success,
      amount_cents: 10000
    )
    Invoice.create!(
      client: client1,
      billing_month: Date.today,
      status: :processing,
      amount_cents: 10000
    )
    PaymentAttempt.create!(
      invoice: invoice,
      status: :success,
      performed_at: Time.now
    )

    visit root_path

    expect(page).to have_content(I18n.t('view.dashboard.index.title'))
    expect(page).to have_content(I18n.t('view.dashboard.index.description'))
    expect(page).to have_content(I18n.t('view.dashboard.index.message', name: I18n.t('project_name')))

    expect(page).to have_content(I18n.t('view.dashboard.index.cards.total_clients'))
    expect(page).to have_content('3')
    expect(page).to have_content(I18n.t('view.dashboard.index.cards.total_clients_invoiced'))
    expect(page).to have_content('1')
    expect(page).to have_content(I18n.t('view.dashboard.index.cards.total_clients_processing'))
    expect(page).to have_content(I18n.t('view.dashboard.index.cards.total_clients_not_invoiced'))
  end
end
