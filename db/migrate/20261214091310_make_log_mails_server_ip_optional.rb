# Some servers cannot detect their own IP and send "ip-sconosciuto": the log is kept with no IP.
class MakeLogMailsServerIpOptional < ActiveRecord::Migration[8.1]
  def change
    change_column_null :log_mails, :server_ip, true
  end
end
