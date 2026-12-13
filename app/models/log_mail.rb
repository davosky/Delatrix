require "ipaddr"

# A log report received by email: one record per message, attachments joined in content.
class LogMail < ApplicationRecord
  validates :log_code, presence: true, uniqueness: true
  validates :server_fqdn, presence: true
  validates :server_ip, presence: true
  validate :server_ip_must_be_an_ip_address
  validates :log_date, presence: true
  validates :content, presence: true
  validates :message_id, presence: true, uniqueness: true

  scope :newest_first, -> { order(log_date: :desc, log_code: :desc) }

  private

  def server_ip_must_be_an_ip_address
    IPAddr.new(server_ip.to_s)
  rescue IPAddr::InvalidAddressError
    errors.add(:server_ip, :invalid)
  end
end
