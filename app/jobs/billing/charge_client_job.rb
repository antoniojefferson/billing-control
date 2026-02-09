module Billing
  class ChargeClientJob < ApplicationJob
    queue_as :default

    def perform(client_id, reference_date = Date.today)
      client = Client.find_by(id: client_id)
      return unless client&.active?

      Billing::ChargeClientService.call(client: client, reference_date: reference_date)
    rescue => e
      Rails.logger.error("[Billing::ChargeClientJob] Unexpected error for client=#{client_id}: #{e.class} #{e.message}\n#{e.backtrace.first(10).join("\n")}")
    end
  end
end
