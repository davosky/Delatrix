class User < ApplicationRecord
  ROLES = %w[admin regular].freeze

  # Login by username; no self sign-up, no email-based recovery.
  devise :database_authenticatable, :rememberable, :lockable

  enum :role, ROLES.index_by(&:itself), default: "regular", validate: true

  normalizes :username, with: ->(value) { value.strip.downcase }
  normalizes :email, with: ->(value) { value.strip.downcase.presence }

  validates :username, presence: true, uniqueness: { case_sensitive: false },
                       length: { in: 3..50 }, format: { with: /\A[a-z0-9._-]+\z/ }
  validates :first_name, :last_name, presence: true, length: { maximum: 100 }
  validates :region, :province, length: { maximum: 100 }
  validates :email, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_nil: true
  validates :password, presence: true, confirmation: true, if: :password_required?
  validates :password, length: { within: Devise.password_length }, allow_blank: true

  def full_name
    "#{first_name} #{last_name}"
  end

  private

  def password_required?
    new_record? || password.present? || password_confirmation.present?
  end
end
