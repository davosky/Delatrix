require "rails_helper"

RSpec.describe "db/seeds.rb" do
  def load_seeds = load Rails.root.join("db/seeds.rb")

  it "crea l'amministratore fittizio" do
    load_seeds
    expect(User.find_by(username: "utente")).to be_admin
  end

  it "è idempotente" do
    2.times { load_seeds }
    expect(User.where(username: "utente").count).to eq(1)
  end
end
