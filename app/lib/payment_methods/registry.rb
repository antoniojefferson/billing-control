module PaymentMethods
  module Registry
    module_function

    # :nocov:
    def ensure_eager_loaded_once
      return if @eager_loaded

      if Rails.env.production?
        Rails.application.eager_load!
        @eager_loaded = true
      else
        Rails.autoloaders.main.eager_load
      end
    end
    # :nocov:

    def all
      Rails.application.eager_load!
      PaymentMethods::Base.descendants
        .reject { |klass| klass == PaymentMethods::Base }
        .select(&:enabled?)
        .sort_by(&:label)
    end

    def find(key)
      all.find { |klass| klass.key == key } or raise "Payment method '#{key}' not found"
    end

    def options_for_select
      all.map { |klass| [ klass.label, klass.key ] }
    end
  end
end
