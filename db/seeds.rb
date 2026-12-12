# Fictitious credentials, safe to publish: used for test/demo only.
# The real development admin must be created manually (rails console), never here.
User.find_or_create_by!(username: "utente") do |user|
  user.first_name = "Utente"
  user.last_name = "Demo"
  user.role = "admin"
  user.password = "pAssword1234567"
  user.password_confirmation = "pAssword1234567"
end
