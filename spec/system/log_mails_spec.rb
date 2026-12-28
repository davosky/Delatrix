require "rails_helper"

RSpec.describe "Consultazione dei log" do
  let!(:web) { create(:log_mail, server_fqdn: "web1.example.test", server_ip: "192.0.2.10") }
  let!(:db) { create(:log_mail, server_fqdn: "db1.example.test", server_ip: "198.51.100.7") }

  before do
    create(:jail_summary, log_mail: web, name: "sshd", attempts: 12, top_ip: "203.0.113.5", top_ip_attempts: 7)
    sign_in create(:user)
    visit root_path
    click_link I18n.t("navbar.log_mails")
  end

  it "mostra l'elenco dei log dalla barra di navigazione" do
    expect(page).to have_content("web1.example.test").and have_content("db1.example.test")
  end

  it "filtra l'elenco per FQDN" do
    fill_in "q_server_fqdn_cont", with: "db1"
    click_button I18n.t("log_mails.index.search")
    expect(page).to have_content("db1.example.test")
    expect(page).to have_no_content("web1.example.test")
  end

  it "apre il dettaglio di un log" do
    click_link web.log_code.to_s
    expect(page).to have_content(web.content)
  end

  it "apre il riassunto di un log" do
    within(:xpath, "//tr[td[contains(., 'web1.example.test')]]") { click_link I18n.t("log_mails.index.summary") }
    expect(page).to have_content(I18n.t("fail2ban.jails.sshd")).and have_content(/203\.0\.113\.5\s+7 tentativi/)
    expect(page).to have_content(I18n.t("log_mails.summary.busiest", jail: "sshd", count: 12))
  end

  it "dal riassunto passa al log completo" do
    within(:xpath, "//tr[td[contains(., 'web1.example.test')]]") { click_link I18n.t("log_mails.index.summary") }
    click_link I18n.t("log_mails.summary.full_log")
    expect(page).to have_content(web.content)
  end

  it "non mostra il pulsante Elimina a un operatore" do
    click_link web.log_code.to_s
    expect(page).to have_no_button(I18n.t("log_mails.show.destroy"))
  end

  it "permette a un amministratore di eliminare un log dal pannello" do
    sign_in create(:user, :admin)
    click_link web.log_code.to_s
    click_button I18n.t("log_mails.show.destroy")
    expect(page).to have_content(I18n.t("log_mails.destroy.destroyed")).and have_no_content("web1.example.test")
  end
end
