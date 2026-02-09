class Billing::ChargeClientService
  MAX_ATTEMPTS = 5
  BACKOFF_SCHEDULE = if Rails.env.production?
    # :nocov:
    [ 5.minutes, 30.minutes, 2.hours, 6.hours, 24.hours ]
    # :nocov:
  else
    [ 2.minutes, 3.minutes, 4.minutes, 5.minutes, 6.minutes ]
  end

  def self.call(client:, reference_date: Date.today)
    new(client, reference_date).call
  end

  def initialize(client, reference_date)
    @client = client
    @reference_date = reference_date.to_date
    @billing_month = @reference_date.beginning_of_month
  end

  def call
    strategy = @client.payment_strategy_class
    settings = @client.payment_method_settings

    if strategy && settings.key?('due_day')
      client_due_day = settings.to_h['due_day'].to_i
      due_date = strategy.next_due_date(client_due_day, @reference_date)
    else
      due_date = Date.new(@reference_date.year, @reference_date.month, @client.due_day.to_i.clamp(1, 28))
    end

    return unless due_date == @reference_date

    invoice = find_or_create_invoice

    return if invoice.success?

    attempt_number = (invoice.payment_attempts.maximum(:attempt_number) || 0) + 1

    attempt = invoice.payment_attempts.create!(
      attempt_number: attempt_number,
      status: :processing,
      performed_at: Time.now
    )

    wait_time = BACKOFF_SCHEDULE[[ attempt_number - 1, BACKOFF_SCHEDULE.size - 1 ].min]

    if strategy.nil?
      msg = "Payment strategy not found for key=#{@client.payment_method_key}"
      Rails.logger.error("[Billing] #{msg} for client=#{@client.id} invoice=#{invoice.id}")

      reprocess_charge_client(
        attempt: attempt,
        attempt_number: attempt_number,
        invoice: invoice,
        wait: wait_time,
        requeue_msg: "[Billing] Requeued (strategy missing/disabled) client=#{@client.id} invoice=#{invoice.id} next_attempt=#{attempt_number + 1} in #{wait_time.inspect}",
        failure_msg: "[Billing] Invoice=#{invoice.id} marked as failure after #{attempt_number} attempts due to missing/disabled strategy",
        msg_error: msg
      )

      return invoice
    end

    begin
      strategy.charge!(invoice)
      invoice.update!(status: :success, last_error: nil)
      attempt.update!(status: :success)
      Rails.logger.info("[Billing] Success client=#{@client.id} invoice=#{invoice.id} method=#{strategy.key}")
    rescue => e
      msg = "#{e.class}: #{e.message}"
      Rails.logger.error("[Billing] Charge failed client=#{@client.id} invoice=#{invoice.id} attempt=#{attempt_number} error=#{msg}")

      reprocess_charge_client(
        attempt: attempt,
        attempt_number: attempt_number,
        invoice: invoice,
        wait: wait_time,
        requeue_msg: "[Billing] Requeued client=#{@client.id} invoice=#{invoice.id} attempt=#{attempt_number + 1} in #{wait_time.inspect}",
        failure_msg: "[Billing] Invoice=#{invoice.id} marked as failure after #{attempt_number} attempts",
        msg_error: msg
      )
    end

    invoice
  end

  private

  def find_or_create_invoice
    Invoice.find_or_create_by!(client_id: @client.id, billing_month: @billing_month) do |invoice|
      invoice.status = :pending
      invoice.amount_cents = calculate_amount_cents_for(@client)
    end
  end

  def reprocess_charge_client(attempt:, attempt_number:, invoice:, wait:, requeue_msg:, failure_msg:, msg_error:)
    attempt.update!(status: :failure, error_message: msg_error)
    invoice.update!(last_error: msg_error, status: :processing)

    if attempt_number < MAX_ATTEMPTS
      Billing::ChargeClientJob.set(wait: wait).perform_later(@client.id, @reference_date)
      Rails.logger.info(requeue_msg)
    else
      invoice.update!(status: :failure)
      Rails.logger.warn(failure_msg)
    end
  end

  def calculate_amount_cents_for(client)
    1000
  end
end
