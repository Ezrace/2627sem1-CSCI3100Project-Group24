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

ActiveRecord::Schema[8.1].define(version: 2026_12_09_033404) do
  create_table "audit_logs", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "item_id", null: false
    t.string "action"
    t.text "details"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["item_id"], name: "index_audit_logs_on_item_id"
    t.index ["user_id"], name: "index_audit_logs_on_user_id"
  end

  create_table "claims", force: :cascade do |t|
    t.integer "item_id", null: false
    t.integer "user_id", null: false
    t.string "contact_details"
    t.text "evidence"
    t.string "status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "reviewer_id"
    t.datetime "reviewed_at"
    t.index ["item_id"], name: "index_claims_on_item_id"
    t.index ["item_id"], name: "unique_active_claim_per_item", unique: true, where: "status IN ('pending', 'approved')"
    t.index ["reviewer_id"], name: "index_claims_on_reviewer_id"
    t.index ["user_id"], name: "index_claims_on_user_id"
  end

  create_table "collection_records", force: :cascade do |t|
    t.integer "claim_id", null: false
    t.integer "staff_id"
    t.datetime "collected_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["claim_id"], name: "index_collection_records_on_claim_id"
    t.index ["claim_id"], name: "unique_collection_per_claim", unique: true
  end

  create_table "facilities", force: :cascade do |t|
    t.string "name"
    t.string "location"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_facilities_on_name", unique: true
  end

  create_table "items", force: :cascade do |t|
    t.string "title"
    t.text "description"
    t.string "category"
    t.datetime "found_at"
    t.string "status"
    t.integer "facility_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "found_location"
    t.text "distinguishing_features"
    t.index ["facility_id"], name: "index_items_on_facility_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "name"
    t.string "email"
    t.string "password_digest"
    t.string "role"
    t.integer "facility_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["facility_id"], name: "index_users_on_facility_id"
  end

  add_foreign_key "audit_logs", "items"
  add_foreign_key "audit_logs", "users"
  add_foreign_key "claims", "items"
  add_foreign_key "claims", "users"
  add_foreign_key "claims", "users", column: "reviewer_id"
  add_foreign_key "collection_records", "claims"
  add_foreign_key "items", "facilities"
  add_foreign_key "users", "facilities"
end
