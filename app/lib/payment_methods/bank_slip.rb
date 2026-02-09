module PaymentMethods
  class BankSlip < Base
    def self.key = 'bank_slip'
    def self.label = I18n.t!('payment_methods.bank_slip.label')

    def self.form_fields(settings = {})
      [
        {
          name: 'cpf_cnpj',
          label: I18n.t!('payment_methods.bank_slip.fields.cpf_cnpj'),
          type: 'string',
          required: true,
          responsive_class: 'col-12',
          value: settings.empty? ? '' : settings['cpf_cnpj']
        }
      ]
    end

    def self.validate_settings!(settings)
      errors = []
      errors << "cpf_cnpj => #{I18n.t!('payment_methods.bank_slip.errors.cpf_cnpj.required')}" if settings['cpf_cnpj'].to_s.strip.empty?
      raise errors.join('|') unless errors.empty?
    end

    def self.charge!(invoice)
      Rails.logger.info I18n.t!('payment_methods.bank_slip.charge', invoice: invoice.id, client: invoice.client_id)
      :ok
    end

    def self.enabled?
      ENV.fetch('BANK_SLIP_ENABLED', 'false').casecmp('true').zero?
    end
  end
end
