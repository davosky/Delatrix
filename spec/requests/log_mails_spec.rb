require "rails_helper"

RSpec.describe "LogMails" do
  let!(:log_mail) { create(:log_mail, server_fqdn: "web1.example.test") }
  let(:user) { create(:user) }

  context "quando l'utente non è autenticato" do
    it "rimanda al login" do
      get log_mails_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context "quando l'utente è operatore" do
    before { sign_in user }

    it "mostra l'elenco dei log" do
      get log_mails_path
      expect(response.body).to include("web1.example.test")
    end

    it "mostra il dettaglio con il contenuto" do
      get log_mail_path(log_mail)
      expect(response.body).to include("Ban 203.0.113.5")
      expect(response.body).not_to include(I18n.t("log_mails.show.destroy"))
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
