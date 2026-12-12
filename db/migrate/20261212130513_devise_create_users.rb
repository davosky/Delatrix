# frozen_string_literal: true

class DeviseCreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      ## Profile
      t.string :username,   null: false
      t.string :first_name, null: false
      t.string :last_name,  null: false
      t.string :region
      t.string :province
      t.string :role,       null: false, default: "regular"

      ## Database authenticatable (email optional: login is by username)
      t.string :email
      t.string :encrypted_password, null: false, default: ""

      ## Rememberable
      t.datetime :remember_created_at

      ## Lockable
      t.integer  :failed_attempts, default: 0, null: false
      t.datetime :locked_at

      t.timestamps null: false
    end

    add_index :users, "lower(username)", unique: true, name: "index_users_on_lower_username"
    add_index :users, :email, unique: true, where: "email IS NOT NULL"
    add_index :users, :role
  end
end
