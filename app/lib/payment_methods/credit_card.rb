module PaymentMethods
  class CreditCard < Base
    def self.key = 'credit_card'
    def self.label = I18n.t!('payment_methods.credit_card.label')

    def self.form_fields(settings = {})
      [
        {
          name: 'holder_name',
          label: I18n.t!('payment_methods.credit_card.fields.holder_name'),
          type: 'string',
          required: true,
          responsive_class: 'col-3 col-sm-12 col-md-3 ',
          value: settings.empty? ? '' : settings['holder_name']
        }, {
          name: 'last4',
          label: I18n.t!('payment_methods.credit_card.fields.last4'),
          type: 'integer',
          required: true,
          responsive_class: 'col-3 col-sm-12 col-md-3 ',
          value: settings.empty? ? '' : settings['last4']
        }, {
          name: 'card_flag',
          label: I18n.t!('payment_methods.credit_card.fields.card_flag'),
          type: 'select',
          required: true,
          responsive_class: 'col-3 col-sm-12 col-md-3 ',
          value: settings.empty? ? '' : settings['card_flag'],
          options: [
            {
              label: 'Visa',
              value: 'visa'
            }, {
              label: 'MasterCard',
              value: 'master_card'
            }, {
              label: 'American Express',
              value: 'american_express'
            }, {
              label: 'Elo',
              value: 'elo'
            }
          ]
        }, {
          name: 'due_day',
          label: I18n.t!('payment_methods.credit_card.fields.due_day'),
          type: 'integer',
          required: true,
          responsive_class: 'col-3 col-sm-12 col-md-3 ',
          value: settings.empty? ? '' : settings['due_day']
        }
      ]
    end

    def self.validate_settings!(settings)
      errors = []
      errors << "holder_name => #{I18n.t!('payment_methods.credit_card.errors.field.holder_name.required')}" if settings['holder_name'].to_s.strip.empty?
      errors << "last4 => #{I18n.t!('payment_methods.credit_card.errors.field.last4.required')}" if settings['last4'].to_s.strip.empty?
      errors << "last4 => #{I18n.t!('payment_methods.credit_card.errors.field.last4.necessary_digits')}" if settings['last4'].to_s.strip.present? && settings['last4'].to_s.strip.length > 4
      errors << "card_flag => #{I18n.t!('payment_methods.credit_card.errors.field.card_flag.required')}" if settings['card_flag'].to_s.strip.empty?
      errors << "due_day => #{I18n.t!('payment_methods.credit_card.errors.field.due_day.required')}" if settings['due_day'].to_s.strip.empty?
      errors << "due_day => #{I18n.t!('payment_methods.credit_card.errors.field.due_day.interval')}" if settings['due_day'].to_i.present? && !settings['due_day'].to_i.between?(1, 28)
      raise errors.join('|') unless errors.empty?
    end

    def self.charge!(invoice)
      Rails.logger.info I18n.t!('payment_methods.credit_card.charge', invoice: invoice.id, client: invoice.client_id)
      :ok
    end

    def self.next_due_date(client_due_day, reference_date = Date.today)
      value = client_due_day.to_i
      value = value.clamp(1, 28)
      build_date(reference_date, value)
    end

    def self.enabled?
      ENV.fetch('CREDIT_CARD_ENABLED', 'false').casecmp('true').zero?
    end
  end
end
