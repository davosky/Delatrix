require "rails_helper"

RSpec.describe LogMailPolicy do
  let(:log_mail) { build(:log_mail) }

  context "quando l'utente è amministratore" do
    subject(:policy) { described_class.new(build(:user, :admin), log_mail) }

    it "può vedere ed eliminare i log" do
      expect([ policy.index?, policy.show?, policy.destroy? ]).to all(be(true))
    end
  end

  context "quando l'utente è operatore" do
    subject(:policy) { described_class.new(build(:user), log_mail) }

    it "può vedere i log e avviarne lo scarico" do
      expect([ policy.index?, policy.show?, policy.summary?, policy.fetch?, policy.fetch_status? ]).to all(be(true))
    end

    it "non può eliminare, creare o modificare i log" do
      expect([ policy.destroy?, policy.create?, policy.update? ]).to all(be(false))
    end
  end

  it "mostra tutti i log a ogni utente" do
    saved = create(:log_mail)
    expect(described_class::Scope.new(build(:user), LogMail).resolve).to include(saved)
  end
end
