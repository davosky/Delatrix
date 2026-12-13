# fail2ban figures for one jail of one LogMail, computed at import by Fail2banSummary.
class JailSummary < ApplicationRecord
  belongs_to :log_mail

  validates :name, presence: true, uniqueness: { scope: :log_mail_id }
  validates :attempts, :banned, :unbanned, :top_ip_attempts, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  scope :by_name, -> { order(:name) }
end
