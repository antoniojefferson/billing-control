module PaymentMethods
  class Pix < Base
    def self.key = 'pix'
    def self.label = I18n.t!('payment_methods.pix.label')

    def self.form_fields(settings = {})
      [
        {
          name: 'key_pix',
          label: I18n.t!('payment_methods.pix.fields.key_pix'),
          type: 'string',
          required: true,
          responsive_class: 'col-12',
          value: settings.empty? ? '' : settings['key']
        }
      ]
    end

    def self.validate_settings!(settings)
      errors = []
      errors << "key_pix => #{I18n.t!('payment_methods.pix.errors.field.key_pix.required')}" if settings['key_pix'].to_s.strip.empty?
      raise errors.join('|') unless errors.empty?
    end

    def self.charge!(invoice)
      Rails.logger.info I18n.t!('payment_methods.pix.charge', invoice: invoice.id, client: invoice.client_id)
      :ok
    end

    def self.enabled?
      ENV.fetch('PIX_ENABLED', 'false').casecmp('true').zero?
    end
  end
end
