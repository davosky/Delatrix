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

ActiveRecord::Schema[8.1].define(version: 2026_12_13_170624) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "jail_summaries", force: :cascade do |t|
    t.bigint "log_mail_id", null: false
    t.string "name", null: false
    t.integer "attempts", default: 0, null: false
    t.integer "banned", default: 0, null: false
    t.integer "unbanned", default: 0, null: false
    t.string "top_ip"
    t.integer "top_ip_attempts", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["log_mail_id", "name"], name: "index_jail_summaries_on_log_mail_id_and_name", unique: true
    t.index ["log_mail_id"], name: "index_jail_summaries_on_log_mail_id"
    t.index ["name"], name: "index_jail_summaries_on_name"
  end

  create_table "log_mails", force: :cascade do |t|
    t.integer "log_code", null: false
    t.string "server_fqdn", null: false
    t.string "server_ip", null: false
    t.date "log_date", null: false
    t.text "content", null: false
    t.string "message_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["log_code"], name: "index_log_mails_on_log_code", unique: true
    t.index ["log_date"], name: "index_log_mails_on_log_date"
    t.index ["message_id"], name: "index_log_mails_on_message_id", unique: true
    t.index ["server_fqdn"], name: "index_log_mails_on_server_fqdn"
  end

  create_table "users", force: :cascade do |t|
    t.string "username", null: false
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.string "region"
    t.string "province"
    t.string "role", default: "regular", null: false
    t.string "email"
    t.string "encrypted_password", default: "", null: false
    t.datetime "remember_created_at"
    t.integer "failed_attempts", default: 0, null: false
    t.datetime "locked_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower((username)::text)", name: "index_users_on_lower_username", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true, where: "(email IS NOT NULL)"
    t.index ["role"], name: "index_users_on_role"
  end

  add_foreign_key "jail_summaries", "log_mails", on_delete: :cascade
end
