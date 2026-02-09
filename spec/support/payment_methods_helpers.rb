module PaymentMethodsHelpers
  def stub_fake_payment_strategies
    fake_strategy_bank_slip = Class.new do
      def self.key; 'bank_slip'; end
      def self.label; 'Bank slip'; end
      def self.validate_settings!(_); true; end
      def self.next_due_date(*_); end
      def self.charge!(*_); end
      def self.form_fields(settings = {});
        [
          {
            name: 'cpf_cnpj',
            label: 'CPF/CNPJ',
            type: 'string',
            required: true,
            responsive_class: 'col-12',
            value: settings.empty? ? '' : settings['cpf_cnpj']
          }
        ]
      end
    end

    fake_strategy_credit_card = Class.new do
      def self.key; 'credit_card'; end
      def self.label; 'Credit card'; end
      def self.next_due_date(*_); end
      def self.charge!(*_); end
      def self.validate_settings!(settings = {});
        errors = []
        errors << 'holder_name => Holder name is mandatory' if settings['holder_name'].to_s.strip.empty?
        errors << 'last4 => Last 4 digits of the card are mandatory' if settings['last4'].to_s.strip.empty?
        errors << 'card_flag => Card flag is mandatory' if settings['card_flag'].to_s.strip.empty?
        errors << 'due_day => Card due day is mandatory' if settings['due_day'].to_s.strip.empty?
        raise errors.join('|') unless errors.empty?
      end
      def self.form_fields(settings = {})
        [
          {
            name: 'holder_name',
            label: 'Holder name',
            type: 'string',
            required: true,
            responsive_class: 'col-4',
            value: settings.empty? ? '' : settings['holder_name']
          }, {
            name: 'last4',
            label: 'Last 4 digits of the card',
            type: 'integer',
            required: true,
            responsive_class: 'col-3',
            value: settings.empty? ? '' : settings['last4']
          }, {
            name: 'card_flag',
            label: 'Card flag',
            type: 'select',
            required: true,
            responsive_class: 'col-3',
            value: settings.empty? ? '' : settings['card_flag'],
            options: [
              {
                label: 'MasterCard',
                value: 'master_card'
              }
            ]
          }, {
            name: 'due_day',
            label: 'Card due day',
            type: 'integer',
            required: true,
            responsive_class: 'col-2',
            value: settings.empty? ? '' : settings['due_day']
          }
        ]
      end
    end

    allow(PaymentMethods::Registry).to receive(:all).and_return([
      fake_strategy_bank_slip,
      fake_strategy_credit_card
    ])

    allow(PaymentMethods::Registry).to receive(:find) do |key|
      case key.to_s
      when 'bank_slip' then fake_strategy_bank_slip
      when 'credit_card' then fake_strategy_credit_card
      else
        raise "Payment method '#{key}' not found (test stub)"
      end
    end
  end
end
