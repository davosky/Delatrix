require "rails_helper"

RSpec.describe "Welcome" do
  let(:user) { create(:user, first_name: "Mario") }

  before { sign_in user }

  it "saluta l'utente per nome" do
    get root_path
    expect(response.body).to include("Benvenuto, Mario")
  end

  it "mostra la barra di navigazione con il pulsante per uscire" do
    get root_path
    expect(response.body).to include(destroy_user_session_path, I18n.t("navbar.sign_out"))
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
