class DashboardController < ApplicationController
  def index
    @total_clients = Client.count
    @total_client_invoiced   = Invoice.where(status: :success).distinct.count(:client_id)
    @total_client_processing = Invoice.where(status: :processing).distinct.count(:client_id)
    @total_client_no_invoice = Client.where.not(id: Invoice.select(:client_id)).count
  end
end
