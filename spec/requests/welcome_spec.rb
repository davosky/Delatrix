require "rails_helper"

RSpec.describe "Welcome" do
  let(:user) { create(:user, first_name: "Mario") }

  before { sign_in user }

  it "mostra la presentazione e il nome dell'utente" do
    get root_path
    expect(response.body).to include(I18n.t("welcome.index.intro"), user.full_name)
  end

  it "mostra la barra di navigazione con il pulsante per uscire" do
    get root_path
    expect(response.body).to include(destroy_user_session_path, I18n.t("navbar.sign_out"))
  end

  it "mostra Amministrazione nel menu solo agli amministratori" do
    get root_path
    expect(response.body).not_to include(I18n.t("navbar.admin"))
    sign_in create(:user, :admin)
    get root_path
    expect(response.body).to include(admin_root_path, I18n.t("navbar.admin"))
  end

  it "usa il tema scuro e la lingua italiana" do
    get root_path
    expect(response.body).to include('lang="it"', 'data-theme="dark"')
  end

  it "fa chiudere automaticamente i messaggi flash" do
    sign_out user
    post user_session_path, params: { user: { username: user.username, password: "pAssword1234567" } }
    follow_redirect!
    expect(response.body).to include('data-controller="auto-dismiss"')
  end
end
