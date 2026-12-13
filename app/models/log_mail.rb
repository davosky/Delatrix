require "ipaddr"

# A log report received by email: one record per message, attachments joined in content.
class LogMail < ApplicationRecord
  has_many :jail_summaries, dependent: :delete_all

  validates :log_code, presence: true, uniqueness: true
  validates :server_fqdn, presence: true
  validates :server_ip, presence: true
  validate :server_ip_must_be_an_ip_address
  validates :log_date, presence: true
  validates :content, presence: true
  validates :message_id, presence: true, uniqueness: true

  scope :newest_first, -> { order(log_date: :desc, log_code: :desc) }

  # Ransack allowlist: only these columns can be searched from params.
  def self.ransackable_attributes(_auth_object = nil) = %w[log_date server_ip server_fqdn]
  def self.ransackable_associations(_auth_object = nil) = []

  # The jail with the most attack attempts, nil when no jail has any.
  def busiest_jail = jail_summaries.select { |jail| jail.attempts.positive? }.max_by(&:attempts)

  private

  def server_ip_must_be_an_ip_address
    IPAddr.new(server_ip.to_s)
  rescue IPAddr::InvalidAddressError
    errors.add(:server_ip, :invalid)
  end
end
