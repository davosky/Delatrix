require "rails_helper"

RSpec.describe "LogMails" do
  let!(:log_mail) { create(:log_mail, server_fqdn: "web1.example.test") }
  let(:user) { create(:user) }

  context "quando l'utente non è autenticato" do
    it "rimanda al login" do
      get log_mails_path
      expect(response).to redirect_to(new_user_session_path)
    end

    it "non comunica lo stato dello scarico" do
      get fetch_status_log_mails_path(job_id: "abc"), as: :json
      expect(response).to have_http_status(:unauthorized)
    end

    it "non avvia lo scarico dei log" do
      expect { post fetch_log_mails_path }.not_to have_enqueued_job(LogMailFetchJob)
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context "quando l'utente è operatore" do
    before { sign_in user }

    it "mostra l'elenco dei log" do
      get log_mails_path
      expect(response.body).to include("web1.example.test")
    end

    context "quando cerca" do
      let!(:other) do
        create(:log_mail, server_fqdn: "db1.example.test", server_ip: "198.51.100.7", log_date: Date.new(2026, 1, 2))
      end

      it "filtra per FQDN" do
        get log_mails_path, params: { q: { server_fqdn_cont: "db1" } }
        expect(response.body).to include("db1.example.test")
        expect(response.body).not_to include("web1.example.test")
      end

      it "filtra per IP" do
        get log_mails_path, params: { q: { server_ip_cont: "198.51" } }
        expect(response.body).to include("db1.example.test")
        expect(response.body).not_to include("web1.example.test")
      end

      it "filtra per data del log" do
        get log_mails_path, params: { q: { log_date_eq: "2026-01-02" } }
        expect(response.body).to include("db1.example.test")
        expect(response.body).not_to include("web1.example.test")
      end

      it "ignora i campi non ammessi" do
        get log_mails_path, params: { q: { content_cont: "nulla" } }
        expect(response.body).to include("db1.example.test", "web1.example.test")
      end
    end

    it "prepara accanto all'elenco il pannello per il dettaglio" do
      get log_mails_path
      expect(response.body).to include('id="log_mails_table"', 'id="log_mail_detail"',
                                       'data-turbo-frame="log_mail_detail"')
    end

    it "restituisce il dettaglio dentro il pannello" do
      get log_mail_path(log_mail), headers: { "Turbo-Frame" => "log_mail_detail" }
      expect(response.body).to include('id="log_mail_detail"', "Ban 203.0.113.5")
    end

    it "mostra il riassunto per jail nel pannello" do
      create(:jail_summary, log_mail: log_mail, name: "sshd", top_ip: "203.0.113.99")
      get summary_log_mail_path(log_mail), headers: { "Turbo-Frame" => "log_mail_detail" }
      expect(response.body).to include('id="log_mail_detail"', I18n.t("fail2ban.jails.sshd"), "203.0.113.99")
    end

    # Attempts, banned IPs and attempts of the top IP: value => expected colours.
    { [ 100, 50, 50 ] => %w[text-white text-white text-white],
      [ 500, 100, 100 ] => %w[text-warning text-warning text-warning],
      [ 501, 101, 101 ] => %w[text-error-light text-error-light text-error-light] }.each do |values, colors|
      it "colora tentativi, IP bloccati e IP più insistente con i valori #{values.join(', ')}" do
        create(:jail_summary, log_mail: log_mail, attempts: values[0], banned: values[1], top_ip_attempts: values[2])
        get summary_log_mail_path(log_mail)
        cells = response.parsed_body.css("tbody td")
        expect([ cells[2], cells[3], cells[5].at_css("div") ].map { |node| node[:class].split.last }).to eq(colors)
      end
    end

    it "mostra un trattino quando la jail non ha un IP più insistente" do
      create(:jail_summary, log_mail: log_mail, top_ip: nil, top_ip_attempts: 0)
      get summary_log_mail_path(log_mail)
      expect(response.parsed_body.css("tbody td").last.text.strip).to eq("—")
    end

    it "mette il bottone Riassunto in ogni riga" do
      get log_mails_path
      expect(response.body).to include(summary_log_mail_path(log_mail), I18n.t("log_mails.index.summary"))
    end

    it "mostra il dettaglio con il contenuto" do
      get log_mail_path(log_mail)
      expect(response.body).to include("Ban 203.0.113.5")
      expect(response.body).not_to include(I18n.t("log_mails.show.destroy"))
    end

    context "quando l'IP del server è sconosciuto" do
      let!(:log_mail) { create(:log_mail, server_ip: nil) }

      it "lo indica nell'elenco e nel dettaglio" do
        get log_mails_path
        expect(response.body).to include(I18n.t("log_mails.unknown_ip"))
        get log_mail_path(log_mail)
        expect(response.body).to include(I18n.t("log_mails.unknown_ip"))
      end
    end

    it "mette il bottone per scaricare i log" do
      get log_mails_path
      expect(response.body).to include(fetch_log_mails_path, I18n.t("log_mails.index.fetch"))
    end

    it "avvia lo scarico dei log in background" do
      expect { post fetch_log_mails_path }.to have_enqueued_job(LogMailFetchJob)
      expect(response).to redirect_to(log_mails_path)
    end

    it "dopo l'avvio segue lo scarico, solo fino al caricamento successivo" do
      post fetch_log_mails_path
      follow_redirect!
      expect(response.body).to include('data-controller="fetch-status"', fetch_status_log_mails_path)
      get log_mails_path
      expect(response.body).not_to include('data-controller="fetch-status"')
    end

    %w[running done failed].each do |status|
      it "comunica lo stato dello scarico: #{status}" do
        allow(LogMailFetchJob).to receive(:status).with("abc").and_return(status)
        get fetch_status_log_mails_path(job_id: "abc")
        expect(response.parsed_body).to eq("status" => status, "message" => I18n.t!("log_mails.fetch_status.#{status}"))
      end
    end

    it "rifiuta la richiesta di stato senza l'id dello scarico" do
      get fetch_status_log_mails_path
      expect(response).to have_http_status(:bad_request)
    end

    it "avvisa quando il riassunto non ha eventi" do
      get summary_log_mail_path(log_mail)
      expect(response.body).to include(I18n.t("log_mails.summary.empty"))
    end

    it "avvisa quando la ricerca non trova log" do
      get log_mails_path, params: { q: { server_fqdn_cont: "inesistente" } }
      expect(response.body).to include(I18n.t("log_mails.index.empty"))
    end

    it "non può eliminare un log" do
      expect { delete log_mail_path(log_mail) }.not_to change(LogMail, :count)
      expect(response).to redirect_to(root_path)
    end
  end

  context "quando l'utente è amministratore" do
    before { sign_in create(:user, :admin) }

    it "elimina un log" do
      expect { delete log_mail_path(log_mail) }.to change(LogMail, :count).by(-1)
      expect(response).to redirect_to(log_mails_path)
    end
  end
end
