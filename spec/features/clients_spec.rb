require 'rails_helper'

RSpec.feature 'Client management', type: :feature do
  before do
    I18n.locale = :'en-US'
    stub_fake_payment_strategies
  end

  scenario 'User sees empty list and can navigate to new client form' do
    visit clients_path

    expect(page).to have_content(I18n.t('view.client.index.title'))
    expect(page).to have_link(I18n.t('view.client.buttons.register'), href: new_client_path)
  end

  scenario 'User gets an error when trying to create a client with an empty form' do
    visit new_client_path

    click_on I18n.t('buttons.save')

    error_name = I18n.t(
      'errors.format',
      attribute: I18n.t('activerecord.attributes.client.name'),
      message: I18n.t('errors.messages.blank')
    )
    error_due_day = I18n.t('activerecord.errors.models.client.attributes.due_day.inclusion')
    error_payment_method_key = I18n.t(
      'errors.format',
      attribute: I18n.t('activerecord.attributes.client.payment_method_key'),
      message: I18n.t('errors.messages.blank')
    )
    expect(page).to have_content(error_name)
    expect(page).to have_content(error_due_day)
    expect(page).to have_content(error_payment_method_key)
  end

  scenario 'User receives error when trying to create a client without billing fields' do
    visit new_client_path

    fill_in I18n.t('activerecord.attributes.client.name'), with: 'Acme Corp'
    fill_in I18n.t('activerecord.attributes.client.due_day'), with: 10
    select 'Credit card', from: I18n.t('activerecord.attributes.client.payment_method_key')

    click_on I18n.t('buttons.save')

    holder_name_error = 'Holder name is mandatory'
    last4_error = 'Last 4 digits of the card are mandatory'
    card_flag_error = 'Card flag is mandatory'
    due_day_error = 'Card due day is mandatory'

    expect(page).to have_content(holder_name_error)
    expect(page).to have_content(last4_error)
    expect(page).to have_content(card_flag_error)
    expect(page).to have_content(due_day_error)
  end

  scenario 'User creates a client successfully' do
    visit new_client_path

    fill_in I18n.t('activerecord.attributes.client.name'), with: 'Acme Corp'
    fill_in I18n.t('activerecord.attributes.client.due_day'), with: 10
    select 'Credit card', from: I18n.t('activerecord.attributes.client.payment_method_key')
    fill_in 'Holder name', with: 'Acme S C Corp'
    fill_in 'Last 4 digits', with: 3245
    select 'MasterCard', from: 'Card flag'
    fill_in 'Card due day', with: 10
    check I18n.t('activerecord.attributes.client.active')
    click_on I18n.t('buttons.save')

    expect(page).to have_content(I18n.t('activerecord.models.client.messages.created'))
    expect(page).to have_content('Acme Corp')
  end

  scenario 'User views an existing client' do
    client = Client.create!(
      name: 'Acme Corp',
      due_day: 10,
      payment_method_key: 'credit_card',
      payment_method_settings: {
        holder_name: 'Acme S C Corp',
        last4: '3245',
        card_flag: 'master_card',
        due_day: 10
      },
      active: true
    )
    invoice = Invoice.create!(
      client: client,
      billing_month: Date.today,
      status: :success,
      amount_cents: 10000
    )
    attempt = PaymentAttempt.create!(
      invoice: invoice,
      status: :success,
      performed_at: Time.now
    )

    visit client_path(client, locale: I18n.locale)

    expect(page).to have_content(client.name)
    expect(page).to have_content(I18n.t('activerecord.attributes.client.due_day'))
    expect(page).to have_content(client.due_day)

    expect(page).to have_content(I18n.t('activerecord.attributes.client.payment_method_key'))
    expect(page).to have_content(client.payment_method_key)

    expect(page).to have_content(I18n.t("activerecord.models.client.messages.active.#{client.active}"))

    expect(page).to have_content(I18n.t('activerecord.models.invoice.other'))

    expect(page).to have_content(I18n.t('activerecord.attributes.invoice.billing_month'))
    expect(page).to have_content(invoice.billing_month.strftime('%m/%Y'))

    expect(page).to have_content(I18n.t("activerecord.attributes.invoice.status.value.#{invoice.status}"))

    expect(page).to have_content(I18n.t('activerecord.attributes.invoice.amount_cents'))
    expect(page).to have_content("R$ #{invoice.amount_cents / 100}")

    expect(page).to have_content(I18n.t('activerecord.models.payment_attempt.other'))

    expect(page).to have_content(I18n.t('activerecord.attributes.payment_attempt.status.label'))
    expect(page).to have_content(I18n.t("activerecord.attributes.payment_attempt.status.value.#{attempt.status}"))

    expect(page).to have_content(I18n.t('activerecord.attributes.payment_attempt.performed_at'))
    expect(page).to have_content(attempt.performed_at.strftime('%d/%m/%Y %H:%M:%S'))

    expect(page).to have_content(I18n.t('activerecord.attributes.payment_attempt.error_message'))
  end

  scenario 'User views an invoiced client with pending status and an attempt being processed' do
    client = Client.create!(
      name: 'Acme Corp',
      due_day: 10,
      payment_method_key: 'credit_card',
      payment_method_settings: {
        holder_name: 'Acme S C Corp',
        last4: '3245',
        card_flag: 'master_card',
        due_day: 10
      },
      active: true
    )
    invoice = Invoice.create!(
      client: client,
      billing_month: Date.today,
      status: :pending,
      amount_cents: 10000
    )
    attempt = PaymentAttempt.create!(
      invoice: invoice,
      status: :processing,
      performed_at: Time.now
    )

    visit client_path(client, locale: I18n.locale)

    expect(page).to have_content(client.name)
    expect(page).to have_content(I18n.t('activerecord.attributes.client.due_day'))
    expect(page).to have_content(client.due_day)

    expect(page).to have_content(I18n.t('activerecord.attributes.client.payment_method_key'))
    expect(page).to have_content(client.payment_method_key)

    expect(page).to have_content(I18n.t("activerecord.models.client.messages.active.#{client.active}"))

    expect(page).to have_content(I18n.t('activerecord.models.invoice.other'))

    expect(page).to have_content(I18n.t('activerecord.attributes.invoice.billing_month'))
    expect(page).to have_content(invoice.billing_month.strftime('%m/%Y'))

    expect(page).to have_content(I18n.t("activerecord.attributes.invoice.status.value.#{invoice.status}"))

    expect(page).to have_content(I18n.t('activerecord.attributes.invoice.amount_cents'))
    expect(page).to have_content("R$ #{invoice.amount_cents / 100}")

    expect(page).to have_content(I18n.t('activerecord.models.payment_attempt.other'))

    expect(page).to have_content(I18n.t('activerecord.attributes.payment_attempt.status.label'))
    expect(page).to have_content(I18n.t("activerecord.attributes.payment_attempt.status.value.#{attempt.status}"))

    expect(page).to have_content(I18n.t('activerecord.attributes.payment_attempt.performed_at'))
    expect(page).to have_content(attempt.performed_at.strftime('%d/%m/%Y %H:%M:%S'))

    expect(page).to have_content(I18n.t('activerecord.attributes.payment_attempt.error_message'))
  end

  scenario 'User views an invoiced customer with processing status and a failed attempt' do
    client = Client.create!(
      name: 'Acme Corp',
      due_day: 10,
      payment_method_key: 'credit_card',
      payment_method_settings: {
        holder_name: 'Acme S C Corp',
        last4: '3245',
        card_flag: 'master_card',
        due_day: 10
      },
      active: true
    )
    invoice = Invoice.create!(
      client: client,
      billing_month: Date.today,
      status: :processing,
      amount_cents: 10000,
      last_error: 'Failed to process payment'
    )
    attempt = PaymentAttempt.create!(
      invoice: invoice,
      status: :failure,
      performed_at: Time.now,
      error_message: 'Failed to process payment'
    )

    visit client_path(client, locale: I18n.locale)

    expect(page).to have_content(client.name)
    expect(page).to have_content(I18n.t('activerecord.attributes.client.due_day'))
    expect(page).to have_content(client.due_day)

    expect(page).to have_content(I18n.t('activerecord.attributes.client.payment_method_key'))
    expect(page).to have_content(client.payment_method_key)

    expect(page).to have_content(I18n.t("activerecord.models.client.messages.active.#{client.active}"))

    expect(page).to have_content(I18n.t('activerecord.models.invoice.other'))

    expect(page).to have_content(I18n.t('activerecord.attributes.invoice.billing_month'))
    expect(page).to have_content(invoice.billing_month.strftime('%m/%Y'))

    expect(page).to have_content(I18n.t("activerecord.attributes.invoice.status.value.#{invoice.status}"))

    expect(page).to have_content(I18n.t('activerecord.attributes.invoice.amount_cents'))
    expect(page).to have_content("R$ #{invoice.amount_cents / 100}")

    expect(page).to have_content(I18n.t('activerecord.models.payment_attempt.other'))

    expect(page).to have_content(I18n.t('activerecord.attributes.payment_attempt.status.label'))
    expect(page).to have_content(I18n.t("activerecord.attributes.payment_attempt.status.value.#{attempt.status}"))

    expect(page).to have_content(I18n.t('activerecord.attributes.payment_attempt.performed_at'))
    expect(page).to have_content(attempt.performed_at.strftime('%d/%m/%Y %H:%M:%S'))

    expect(page).to have_content(I18n.t('activerecord.attributes.payment_attempt.error_message'))
    expect(page).to have_content(attempt.error_message)
  end

  scenario 'User edits an existing client' do
    client = Client.create!(
      name: 'Acme Corp',
      due_day: 10,
      payment_method_key: 'credit_card',
      payment_method_settings: {
        holder_name: 'Acme S C Corp',
        last4: '3245',
        card_flag: 'master_card',
        due_day: 10
      },
      active: true
    )

    visit edit_client_path(client, locale: I18n.locale)
    fill_in I18n.t('activerecord.attributes.client.name'), with: 'Global Industries'
    click_on I18n.t('buttons.save')

    expect(page).to have_content(I18n.t('activerecord.models.client.messages.updated'))
    expect(page).to have_content('Global Industries')
  end

  scenario 'User gets error when trying to update a client with an empty form' do
    client = Client.create!(
      name: 'Acme Corp',
      due_day: 10,
      payment_method_key: 'credit_card',
      payment_method_settings: {
        holder_name: 'Acme S C Corp',
        last4: '3245',
        card_flag: 'master_card',
        due_day: 10
      },
      active: true
    )

    visit edit_client_path(client, locale: I18n.locale)
    fill_in I18n.t('activerecord.attributes.client.name'), with: ''
    fill_in I18n.t('activerecord.attributes.client.due_day'), with: ''
    select I18n.t('actions.select'), from: I18n.t('activerecord.attributes.client.payment_method_key')
    click_on I18n.t('buttons.save')

    error_name = I18n.t(
      'errors.format',
      attribute: I18n.t('activerecord.attributes.client.name'),
      message: I18n.t('errors.messages.blank')
    )
    error_due_day = I18n.t('activerecord.errors.models.client.attributes.due_day.inclusion')
    error_payment_method_key = I18n.t(
      'errors.format',
      attribute: I18n.t('activerecord.attributes.client.payment_method_key'),
      message: I18n.t('errors.messages.blank')
    )
    expect(page).to have_content(error_name)
    expect(page).to have_content(error_due_day)
    expect(page).to have_content(error_payment_method_key)
  end

  scenario 'User tries to edit a non-existent client' do
    client_id = Client.all.size.next

    visit edit_client_path(client_id, locale: I18n.locale)

    expect(page).to have_content(I18n.t('activerecord.models.client.messages.not_found'))
  end

  scenario 'User deletes a client' do
    client = Client.create!(
      name: 'Global Industries',
      due_day: 10,
      payment_method_key: 'credit_card',
      payment_method_settings: {
        holder_name: 'Acme S C Corp',
        last4: '3245',
        card_flag: 'master_card',
        due_day: 10
      },
      active: true
    )

    visit clients_path

    expect(page).to have_content(I18n.t('activerecord.attributes.client.name'))
    expect(page).to have_content(client.name)
    expect(page).to have_content(I18n.t('activerecord.attributes.client.due_day'))
    expect(page).to have_content(client.due_day)
    expect(page).to have_content(I18n.t('activerecord.attributes.client.payment_method_key'))
    expect(page).to have_content(client.payment_method_key)
    expect(page).to have_content(I18n.t('activerecord.attributes.client.active'))
    expect(page).to have_content(I18n.t("activerecord.models.client.messages.active.#{client.active}"))

    find('#delete-btn').click
    click_on I18n.t('buttons.delete')

    expect(page).to have_content(I18n.t('view.client.index.title'))
    expect(page).not_to have_content('Global Industries')
  end
end
