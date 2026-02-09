class CreateClients < ActiveRecord::Migration[8.0]
  def change
    create_table :clients do |t|
      t.string :name
      t.integer :due_day
      t.string :payment_method_key
      t.json :payment_method_settings, null: false, default: {}
      t.boolean :active, default: true

      t.timestamps
    end
  end
end
