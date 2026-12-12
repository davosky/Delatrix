require "rails_helper"

RSpec.describe User do
  subject(:user) { build(:user) }

  it { is_expected.to be_valid }

  context "quando lo username manca o è già usato" do
    it "rifiuta lo username vuoto" do
      user.username = ""
      expect(user).not_to be_valid
    end

    it "rifiuta un duplicato con maiuscole diverse" do
      create(:user, username: "mario")
      user.username = "MARIO"
      expect(user).not_to be_valid
    end
  end

  context "quando l'email non è indicata" do
    it "è valido e salva nil" do
      user.email = ""
      user.save!
      expect(user.reload.email).to be_nil
    end
  end

  context "quando la password è troppo corta" do
    it "non è valido" do
      user.password = "short"
      expect(user).not_to be_valid
    end
  end

  context "quando si aggiorna senza password" do
    it "mantiene la password esistente" do
      user.save!
      expect(user.update(first_name: "Nuovo")).to be(true)
    end
  end

  describe "normalizzazione" do
    it "salva lo username senza spazi e in minuscolo" do
      user.username = "  Mario.Rossi  "
      expect(user.username).to eq("mario.rossi")
    end

    it "salva l'email in minuscolo" do
      user.email = " Mario@Example.IT "
      expect(user.email).to eq("mario@example.it")
    end
  end

  context "quando lo username ha un formato non valido" do
    it "rifiuta caratteri non ammessi" do
      user.username = "mario rossi!"
      expect(user).not_to be_valid
    end

    it "rifiuta username troppo corti" do
      user.username = "ab"
      expect(user).not_to be_valid
    end
  end

  context "quando l'email ha un formato non valido" do
    it "non è valido" do
      user.email = "non-una-email"
      expect(user).not_to be_valid
    end
  end

  context "quando la conferma password non coincide" do
    it "non è valido" do
      user.password_confirmation = "altraPassword123"
      expect(user).not_to be_valid
    end
  end

  describe "#full_name" do
    it "unisce nome e cognome" do
      user.first_name = "Mario"
      user.last_name = "Rossi"
      expect(user.full_name).to eq("Mario Rossi")
    end
  end

  describe "#role" do
    it "è operatore di default" do
      expect(user).to be_regular
    end

    it "rifiuta ruoli sconosciuti" do
      user.role = "root"
      expect(user).not_to be_valid
    end
  end
end
