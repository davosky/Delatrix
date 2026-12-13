class CreateJailSummaries < ActiveRecord::Migration[8.1]
  def change
    create_table :jail_summaries do |t|
      t.references :log_mail, null: false, foreign_key: { on_delete: :cascade }
      t.string :name, null: false
      t.integer :attempts, null: false, default: 0
      t.integer :banned, null: false, default: 0
      t.integer :unbanned, null: false, default: 0
      t.string :top_ip
      t.integer :top_ip_attempts, null: false, default: 0

      t.timestamps
    end
    add_index :jail_summaries, %i[log_mail_id name], unique: true
    add_index :jail_summaries, :name
  end
end
