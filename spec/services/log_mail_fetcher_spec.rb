require "rails_helper"

RSpec.describe LogMailFetcher do
  let(:imap) { instance_double(Net::IMAP, login: true, select: true, uid_store: true, uid_move: true,
                                    disconnect: true, list: nil, create: true) }
  let(:report) do
    Mail.new.tap do |m|
      m.subject = "fail2ban - 88.41.156.158 - multi.example.net - 13-12-2026: fail2ban.log"
      m.message_id = "<abc@example.test>"
      m.add_file(filename: "fail2ban.log", content: "Ban 203.0.113.5\n")
    end
  end
  let(:other) { Mail.new(subject: "Newsletter", message_id: "<n@example.test>", body: "ciao") }

  before do
    stub_const("ENV", ENV.to_h.merge("LOGMAIL_IMAP" => "imap.example.test", "LOGMAIL_PORT" => "993",
                                     "LOGMAIL_CRYPT" => "SSL", "LOGMAIL_USERNAME" => "u", "LOGMAIL_PASSWORD" => "p"))
    allow(Net::IMAP).to receive(:new).with("imap.example.test", port: 993, ssl: true).and_return(imap)
    allow(imap).to receive(:uid_search).with([ "UNSEEN" ]).and_return([ 1, 2 ])
    { 1 => report, 2 => other }.each do |uid, mail|
      data = Net::IMAP::FetchData.new(uid, { "BODY[]" => mail.to_s })
      allow(imap).to receive(:uid_fetch).with(uid, "BODY.PEEK[]").and_return([ data ])
    end
  end

  it "salva i report non letti" do
    expect { described_class.call }.to change(LogMail, :count).by(1)
  end

  it "segna come letti solo i report salvati" do
    described_class.call
    expect(imap).to have_received(:uid_store).with(1, "+FLAGS", [ :Seen ])
    expect(imap).not_to have_received(:uid_store).with(2, any_args)
  end

  it "sposta nella cartella log_letti solo i report salvati" do
    described_class.call
    expect(imap).to have_received(:uid_move).with(1, "log_letti")
    expect(imap).not_to have_received(:uid_move).with(2, any_args)
  end

  it "crea la cartella log_letti se non esiste" do
    described_class.call
    expect(imap).to have_received(:create).with("log_letti")
  end

  it "non ricrea la cartella log_letti se esiste già" do
    allow(imap).to receive(:list).with("", "log_letti").and_return([ :folder ])
    described_class.call
    expect(imap).not_to have_received(:create)
  end

  it "chiude la connessione" do
    described_class.call
    expect(imap).to have_received(:disconnect)
  end
end
