require "rails_helper"

RSpec.describe "Sessions" do
  let!(:user) { create(:user, username: "mario") }
  let(:password) { "pAssword1234567" }

  def sign_in_with(username, pwd)
    post user_session_path, params: { user: { username: username, password: pwd } }
  end

  context "quando l'utente non è autenticato" do
    it "reindirizza la home al login" do
      get root_path
      expect(response).to redirect_to(new_user_session_path)
    end

    it "non mostra messaggi flash nella pagina di login" do
      get root_path
      follow_redirect!
      expect(response.body).not_to include(I18n.t("devise.failure.unauthenticated"))
    end

    it "non offre la casella Ricordami" do
      get new_user_session_path
      expect(response.body).not_to include("remember_me")
    end

    it "non offre link di registrazione o recupero password" do
      get new_user_session_path
      expect(response.body).not_to include("sign_up", "password/new")
    end
  end

  context "quando le credenziali sono corrette" do
    it "accede ignorando maiuscole e spazi nello username" do
      sign_in_with("  MARIO ", password)
      expect(response).to redirect_to(root_path)
    end
  end

  context "quando la password è errata" do
    it "non accede" do
      sign_in_with("mario", "sbagliata123456")
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "blocca l'account dopo 5 tentativi falliti" do
      5.times { sign_in_with("mario", "sbagliata123456") }
      expect(user.reload).to be_access_locked
    end

    it "rifiuta anche la password giusta quando l'account è bloccato" do
      user.lock_access!
      sign_in_with("mario", password)
      get root_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context "quando l'utente esce" do
    it "termina la sessione" do
      sign_in user
      delete destroy_user_session_path
      get root_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end
end
