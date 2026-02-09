module Billing
  class DailyEnqueueJob < ApplicationJob
    queue_as :default

    def perform(reference_date = Date.today)
      billing_month = reference_date.beginning_of_month

      Client.unprocessed_invoice(billing_month).actives.find_each do |client|
        Billing::ChargeClientJob.perform_later(client.id, reference_date)
      end
    end
  end
end
