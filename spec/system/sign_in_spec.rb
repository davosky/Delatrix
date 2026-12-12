require "rails_helper"

RSpec.describe "Accesso" do
  let!(:user) { create(:user, username: "mario", first_name: "Mario") }

  context "quando le credenziali sono corrette" do
    it "accede con lo username e vede la pagina di benvenuto" do
      visit root_path
      fill_in "Nome utente", with: "Mario"
      fill_in "Password", with: "pAssword1234567"
      click_on "Accedi"
      expect(page).to have_content("Benvenuto, Mario")
    end
  end

  context "quando la password è errata" do
    it "resta sul login" do
      visit new_user_session_path
      fill_in "Nome utente", with: "mario"
      fill_in "Password", with: "sbagliata123456"
      click_on "Accedi"
      expect(page).to have_no_content("Benvenuto")
    end
  end
end
