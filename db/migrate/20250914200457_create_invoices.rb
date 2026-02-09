class CreateInvoices < ActiveRecord::Migration[8.0]
  def change
    create_table :invoices do |t|
      t.references :client, null: false, foreign_key: true
      t.date :billing_month, null: false
      t.integer :status, null: false, default: 0
      t.integer :amount_cents
      t.text :last_error

      t.timestamps
    end

    add_index :invoices, [ :client_id, :billing_month ], unique: true, name: "idx_invoices_on_client_id_and_billing_month_unique"
    add_index :invoices, :billing_month
  end
end
