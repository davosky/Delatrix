FactoryBot.define do
  factory :log_mail do
    sequence(:log_code)
    sequence(:message_id) { |n| "msg#{n}@example.test" }
    server_fqdn { "server.example.test" }
    server_ip { "192.0.2.10" }
    log_date { Date.new(2026, 12, 13) }
    content { "2026-12-13 10:00:00 fail2ban.actions: NOTICE [sshd] Ban 203.0.113.5" }
  end
end
