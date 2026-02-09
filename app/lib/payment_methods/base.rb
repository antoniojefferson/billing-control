module PaymentMethods
  class Base
    # :nocov:
    def self.key
      raise NotImplementedError
    end

    def self.label
      self.key.humanize
    end

    def self.form_fields(settings = {})
      []
    end

    def self.validate_settings!(settings)
      true
    end

    def self.charge!(invoice)
      raise NotImplementedError
    end

    def self.next_due_date(client_due_day, reference_date = Date.today)
      day = client_due_day.to_i
      day = day.clamp(1, 28)
      build_date(reference_date, day)
    end

    def self.build_date(ref_date, day)
      Date.new(ref_date.year, ref_date.month, 1).change(day:)
    rescue
      Date.new(ref_date.year, ref_date.month, 28)
    end

    def self.enabled? = true
    # :nocov:
  end
end
