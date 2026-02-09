require 'csv'

class ReportsController < ApplicationController
  include ActionController::Live if Rails.application.config.respond_to?(:action_controller)

  def billed_clients
    month = params[:month].present? ? Date.parse(params[:month]) : Date.current
    respond_to do |format|
      format.csv do
        filename = "billed_clients_#{month.strftime('%Y-%m')}.csv"
        headers['Content-Type'] = 'text/csv'
        headers['Content-Disposition'] = "attachment; filename=\"#{filename}\""
        csv = CSV.generate(headers: true) do |csv|
          csv << %w[client_id client_name billing_month amount_cents payment_method settings status_last_invoice]
          Invoice.where(billing_month: month.beginning_of_month, status: Invoice.statuses[:success]).includes(:client).find_each do |inv|
            csv << [
              inv.client_id,
              inv.client.name,
              inv.billing_month,
              inv.amount_cents,
              inv.client.payment_method_key,
              inv.client.payment_method_settings.to_json,
              inv.status
            ]
          end
        end
        render plain: csv
      end
    end
  end
end
