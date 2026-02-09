require 'rails_helper'
require 'csv'

RSpec.describe 'Report', type: :request do
  before do
    stub_fake_payment_strategies
  end

  describe 'GET /reports/billed_clients (csv)' do
    let(:month) { Date.new(2025, 9, 1) }
    let!(:client1) { create :client }
    let!(:client2) { create :client }

    before do
      Invoice.create!(client: client1, billing_month: month.beginning_of_month, status: :success, amount_cents: 1000)
      Invoice.create!(client: client2, billing_month: month.beginning_of_month - 1.month, status: :success, amount_cents: 2000)
    end

    it 'returns a CSV with only invoices for the requested month and proper headers' do
      get billed_clients_reports_path, params: { month: month.to_s }, headers: { 'ACCEPT' => 'text/csv' }

      expect(response).to have_http_status(:ok)
      expect(response.headers['Content-Type']).to include('text/csv')
      expect(response.headers['Content-Disposition']).to include('billed_clients_2025-09.csv')

      parsed = CSV.parse(response.body, headers: true)
      expect(parsed.headers).to include('client_id', 'client_name', 'billing_month', 'amount_cents', 'payment_method', 'settings')
      expect(parsed.size).to eq(1)

      row = parsed.first
      expect(row['client_id']).to eq(client1.id.to_s)
      expect(row['client_name']).to eq(client1.name)
      expect(row['amount_cents']).to eq('1000')
    end
  end
end
