class CreatePaymentAttempts < ActiveRecord::Migration[8.0]
  def change
    create_table :payment_attempts do |t|
      t.references :invoice, null: false, foreign_key: true
      t.integer :attempt_number, null: false, default: 1
      t.integer :status, null: false, default: 0
      t.text :error_message
      t.datetime :performed_at

      t.timestamps
    end
  end
end
