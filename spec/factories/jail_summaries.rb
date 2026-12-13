FactoryBot.define do
  factory :jail_summary do
    log_mail
    name { "sshd" }
    attempts { 3 }
    banned { 1 }
    unbanned { 1 }
    top_ip { "203.0.113.5" }
    top_ip_attempts { 2 }
  end
end
