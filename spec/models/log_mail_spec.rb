require "rails_helper"

RSpec.describe LogMail do
  it "è valido con la factory" do
    expect(build(:log_mail)).to be_valid
  end

  it "accetta un indirizzo IPv6" do
    expect(build(:log_mail, server_ip: "2001:db8::1")).to be_valid
  end

  it "rifiuta un indirizzo IP non valido" do
    expect(build(:log_mail, server_ip: "server.example.test")).not_to be_valid
  end

  it "accetta un log senza IP" do
    expect(build(:log_mail, server_ip: nil)).to be_valid
  end

  it "richiede i campi obbligatori" do
    log_mail = described_class.new
    expect(log_mail).not_to be_valid
    expect(log_mail.errors.attribute_names)
      .to include(:log_code, :server_fqdn, :log_date, :content, :message_id)
  end

  it "non accetta due volte lo stesso Message-ID" do
    create(:log_mail, message_id: "dup@example.test")
    expect(build(:log_mail, message_id: "dup@example.test")).not_to be_valid
  end

  describe "#busiest_jail" do
    let(:log_mail) { create(:log_mail) }

    it "restituisce la jail con più tentativi" do
      create(:jail_summary, log_mail: log_mail, name: "sshd", attempts: 10)
      create(:jail_summary, log_mail: log_mail, name: "recidive", attempts: 2)
      expect(log_mail.busiest_jail.name).to eq("sshd")
    end

    it "restituisce nil se nessuna jail ha tentativi" do
      create(:jail_summary, log_mail: log_mail, name: "recidive", attempts: 0)
      expect(log_mail.busiest_jail).to be_nil
    end
  end

  it "ordina dal più recente" do
    old = create(:log_mail, log_date: Date.new(2026, 1, 1))
    recent = create(:log_mail, log_date: Date.new(2026, 12, 1))
    expect(described_class.newest_first).to eq([ recent, old ])
  end
end
