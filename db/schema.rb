# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_09_14_200813) do
  create_table "clients", force: :cascade do |t|
    t.string "name"
    t.integer "due_day"
    t.string "payment_method_key"
    t.json "payment_method_settings", default: {}, null: false
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "invoices", force: :cascade do |t|
    t.integer "client_id", null: false
    t.date "billing_month", null: false
    t.integer "status", default: 0, null: false
    t.integer "amount_cents"
    t.text "last_error"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["billing_month"], name: "index_invoices_on_billing_month"
    t.index ["client_id", "billing_month"], name: "idx_invoices_on_client_id_and_billing_month_unique", unique: true
    t.index ["client_id"], name: "index_invoices_on_client_id"
  end

  create_table "payment_attempts", force: :cascade do |t|
    t.integer "invoice_id", null: false
    t.integer "attempt_number", default: 1, null: false
    t.integer "status", default: 0, null: false
    t.text "error_message"
    t.datetime "performed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["invoice_id"], name: "index_payment_attempts_on_invoice_id"
  end

  add_foreign_key "invoices", "clients"
  add_foreign_key "payment_attempts", "invoices"
end
