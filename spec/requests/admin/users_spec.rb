require "rails_helper"

RSpec.describe "Admin::Users" do
  let(:admin) { create(:user, :admin) }
  let(:regular) { create(:user) }
  let(:valid_params) do
    { user: { username: "nuovo", first_name: "Nuovo", last_name: "Utente", role: "regular",
              password: "pAssword1234567", password_confirmation: "pAssword1234567" } }
  end

  context "quando l'utente non è autenticato" do
    it "reindirizza al login" do
      get admin_users_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context "quando l'utente è operatore" do
    before { sign_in regular }

    it "nega l'accesso al pannello" do
      get admin_users_path
      expect(response).to redirect_to(root_path)
    end

    it "non può creare utenti" do
      expect { post admin_users_path, params: valid_params }.not_to change(User, :count)
    end

    it "non può modificare utenti" do
      patch admin_user_path(admin), params: { user: { first_name: "Hack" } }
      expect(admin.reload.first_name).not_to eq("Hack")
    end

    it "non può eliminare utenti" do
      admin
      expect { delete admin_user_path(admin) }.not_to change(User, :count)
    end

    it "non vede il link al pannello" do
      get root_path
      expect(response.body).not_to include(admin_root_path)
    end
  end

  context "quando l'utente è amministratore" do
    before { sign_in admin }

    it "vede il link al pannello" do
      get root_path
      expect(response.body).to include(admin_root_path)
    end

    it "mostra l'elenco senza password cifrate" do
      get admin_users_path
      expect(response.body).not_to include(admin.encrypted_password)
    end

    it "mostra i ruoli in italiano" do
      regular
      get admin_users_path
      expect(response.body).to include("Amministratore", "Operatore")
    end

    it "mostra il ruolo tradotto nel form" do
      get new_admin_user_path
      expect(response.body).to include('<option value="admin">Amministratore</option>')
    end

    it "impedisce al browser di autocompilare la password nel form" do
      get edit_admin_user_path(regular)
      expect(response.body).to include('autocomplete="new-password"')
    end

    it "mostra il dettaglio di un utente" do
      get admin_user_path(regular)
      expect(response.body).to include(regular.username, "Operatore")
    end

    it "mostra il pulsante elimina solo sulle righe degli altri utenti" do
      regular
      get admin_users_path
      expect(response.body).to include(%(action="#{admin_user_path(regular)}"))
      expect(response.body).not_to include(%(action="#{admin_user_path(admin)}"))
    end

    it "mostra gli errori con dati non validi" do
      post admin_users_path, params: { user: { username: "", password: "corta" } }
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "crea un utente" do
      expect { post admin_users_path, params: valid_params }.to change(User, :count).by(1)
    end

    it "aggiorna un utente lasciando vuota la password" do
      patch admin_user_path(regular), params: { user: { first_name: "Cambiato", password: "", password_confirmation: "" } }
      expect(regular.reload.first_name).to eq("Cambiato")
    end

    it "elimina un altro utente" do
      regular
      expect { delete admin_user_path(regular) }.to change(User, :count).by(-1)
    end

    it "non elimina se stesso" do
      expect { delete admin_user_path(admin) }.not_to change(User, :count)
    end
  end

  describe "registrazione pubblica" do
    it "non esiste" do
      expect(Rails.application.routes.url_helpers).not_to respond_to(:new_user_registration_path)
    end
  end
end
