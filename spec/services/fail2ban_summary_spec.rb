require "rails_helper"

RSpec.describe Fail2banSummary do
  subject(:summary) { described_class.call(log) }

  let(:log) do
    <<~LOG
      2026-12-13 03:48:42,147 fail2ban.server         [982]: INFO    rollover performed on /var/log/fail2ban.log
      2026-12-13 03:49:29,525 fail2ban.filter         [982]: INFO    [sshd] Found 203.0.113.5 - 2026-12-13 03:49:29
      2026-12-13 03:49:31,525 fail2ban.filter         [982]: INFO    [sshd] Found 203.0.113.5 - 2026-12-13 03:49:31
      2026-12-13 03:49:40,000 fail2ban.filter         [982]: INFO    [sshd] Found 198.51.100.7 - 2026-12-13 03:49:40
      2026-12-13 03:49:41,000 fail2ban.actions        [982]: NOTICE  [sshd] Ban 203.0.113.5
      2026-12-13 03:59:41,000 fail2ban.actions        [982]: NOTICE  [sshd] 203.0.113.5 already banned
      2026-12-13 04:49:41,000 fail2ban.actions        [982]: NOTICE  [sshd] Unban 203.0.113.5
      2026-12-13 04:50:00,000 fail2ban.actions        [982]: NOTICE  [sshd] Restore Ban 192.0.2.1
      2026-12-13 06:02:49,996 fail2ban.filter         [982]: INFO    [apache-cgi-traversal] Found 2001:db8::1 - 2026-12-13 06:02:49
      2026-12-13 06:02:50,996 fail2ban.actions        [982]: NOTICE  [apache-cgi-traversal] Ban 2001:db8::1
    LOG
  end

  it "ordina le jail per nome" do
    expect(summary.map(&:name)).to eq(%w[apache-cgi-traversal sshd])
  end

  it "conta tentativi, IP bannati e sbannati per jail" do
    expect(summary.last).to have_attributes(name: "sshd", attempts: 3, banned: 1, unbanned: 1)
  end

  it "trova l'IP più insistente" do
    expect(summary.last).to have_attributes(top_ip: "203.0.113.5", top_ip_attempts: 2)
  end

  it "riconosce gli indirizzi IPv6" do
    expect(summary.first).to have_attributes(attempts: 1, banned: 1, top_ip: "2001:db8::1")
  end

  context "quando il log non contiene eventi fail2ban" do
    let(:log) { "riga qualsiasi\n" }

    it "restituisce un riassunto vuoto" do
      expect(summary).to be_empty
    end
  end

  context "quando una jail ha solo ban" do
    let(:log) { "2026-12-13 04:50:00,000 fail2ban.actions [982]: NOTICE  [recidive] Ban 192.0.2.1\n" }

    it "conta il ban senza tentativi" do
      expect(summary.first).to have_attributes(attempts: 0, banned: 1, top_ip: nil, top_ip_attempts: 0)
    end
  end
end
