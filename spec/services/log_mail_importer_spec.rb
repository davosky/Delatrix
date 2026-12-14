require "rails_helper"

RSpec.describe LogMailImporter do
  subject(:import) { described_class.call(mail) }

  let(:subject_line) { "fail2ban - 88.41.156.158 - multi.example.net - 13-12-2026: fail2ban.log" }
  let(:attachment) { "2026-12-13 03:49:29,525 fail2ban.filter [982]: INFO    [sshd] Found 203.0.113.5 - x\n" }
  let(:mail) do
    Mail.new.tap do |m|
      m.subject = subject_line
      m.message_id = "<abc@example.test>"
      m.add_file(filename: "fail2ban.log", content: attachment)
    end
  end

  context "quando la mail è un report valido" do
    it "salva IP, FQDN, data e allegato" do
      expect(import).to have_attributes(
        persisted?: true, server_ip: "88.41.156.158", server_fqdn: "multi.example.net",
        log_date: Date.new(2026, 12, 13), content: attachment, message_id: "abc@example.test"
      )
    end

    it "salva il riassunto per jail" do
      expect(import.jail_summaries.map { |jail| [ jail.name, jail.attempts, jail.top_ip ] })
        .to eq([ [ "sshd", 1, "203.0.113.5" ] ])
    end

    it "assegna un codice log progressivo" do
      create(:log_mail, log_code: 41)
      expect(import.log_code).to eq(42)
    end
  end

  context "quando la mail è già stata importata" do
    it "restituisce il log esistente senza duplicarlo" do
      first = described_class.call(mail)
      expect { import }.not_to change(LogMail, :count)
      expect(import).to eq(first)
    end
  end

  context "quando il soggetto non è nel formato atteso" do
    let(:subject_line) { "Ciao" }

    it { is_expected.to be_nil }
  end

  context "quando la data non esiste" do
    let(:subject_line) { "fail2ban - 88.41.156.158 - multi.example.net - 32-13-2026: fail2ban.log" }

    it { is_expected.to be_nil }
  end

  context "quando la mail non ha allegati" do
    let(:mail) { Mail.new(subject: subject_line, message_id: "<x@example.test>", body: "testo") }

    it { is_expected.to be_nil }
  end

  context "quando l'IP è sconosciuto" do
    let(:subject_line) { "fail2ban - ip-sconosciuto - multi.example.net - 13-12-2026: fail2ban.log" }

    it "salva il log senza IP, con il riassunto" do
      expect(import).to have_attributes(persisted?: true, server_ip: nil, server_fqdn: "multi.example.net")
      expect(JailSummary.count).to be_positive
    end
  end

  context "quando un dato non è valido" do
    before { create(:log_mail, message_id: "other@example.test", log_code: 1) }

    it "restituisce un log non salvato con l'errore, senza riassunto" do
      allow(LogMail).to receive(:maximum).and_return(0)
      expect(import).to have_attributes(persisted?: false)
      expect(import.errors).to include(:log_code)
      expect(JailSummary.count).to eq(0)
    end
  end
end
