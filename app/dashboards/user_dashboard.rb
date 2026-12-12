require "administrate/base_dashboard"

class UserDashboard < Administrate::BaseDashboard
  ATTRIBUTE_TYPES = {
    id: Field::Number,
    username: Field::String,
    first_name: Field::String,
    last_name: Field::String,
    email: Field::Email,
    region: Field::String,
    province: Field::String,
    # Lambda: labels are translated at request time, not at boot.
    role: Field::Select.with_options(
      searchable: false,
      collection: -> { User::ROLES.map { |role| [ User.human_attribute_name("role.#{role}"), role ] } }
    ),
    password: Field::Password,
    password_confirmation: Field::Password,
    failed_attempts: Field::Number,
    locked_at: Field::DateTime,
    created_at: Field::DateTime,
    updated_at: Field::DateTime
  }.freeze

  COLLECTION_ATTRIBUTES = %i[username first_name last_name region province role].freeze

  SHOW_PAGE_ATTRIBUTES = %i[
    username first_name last_name email region province role
    failed_attempts locked_at created_at updated_at
  ].freeze

  # Leave the password blank on edit to keep the current one.
  FORM_ATTRIBUTES = %i[
    username first_name last_name email region province role
    password password_confirmation
  ].freeze

  COLLECTION_FILTERS = {}.freeze

  def display_resource(user)
    "#{user.full_name} (#{user.username})"
  end
end
