class CreateLogMails < ActiveRecord::Migration[8.1]
  def change
    create_table :log_mails do |t|
      t.integer :log_code, null: false
      t.string :server_fqdn, null: false
      t.string :server_ip, null: false
      t.date :log_date, null: false
      t.text :content, null: false
      t.string :message_id, null: false

      t.timestamps
    end
    add_index :log_mails, :log_code, unique: true
    add_index :log_mails, :message_id, unique: true
    add_index :log_mails, :server_fqdn
    add_index :log_mails, :log_date
  end
end
