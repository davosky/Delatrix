require "rails_helper"

RSpec.describe UserPolicy do
  let(:admin) { create(:user, :admin) }
  let(:regular) { create(:user) }

  context "quando l'utente è amministratore" do
    subject(:policy) { described_class.new(admin, regular) }

    it "può gestire gli utenti" do
      expect([ policy.index?, policy.create?, policy.update?, policy.destroy? ]).to all(be(true))
    end

    it "non può eliminare se stesso" do
      expect(described_class.new(admin, admin).destroy?).to be(false)
    end

    it "vede tutti gli utenti" do
      regular
      expect(described_class::Scope.new(admin, User).resolve).to include(admin, regular)
    end
  end

  context "quando l'utente è operatore" do
    subject(:policy) { described_class.new(regular, admin) }

    it "non può gestire gli utenti" do
      expect([ policy.index?, policy.create?, policy.update?, policy.destroy? ]).to all(be(false))
    end

    it "non vede nessun utente" do
      expect(described_class::Scope.new(regular, User).resolve).to be_empty
    end
  end
end
