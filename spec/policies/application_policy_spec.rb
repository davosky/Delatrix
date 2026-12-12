require "rails_helper"

RSpec.describe ApplicationPolicy do
  subject(:policy) { described_class.new(user, Object.new) }

  let(:user) { build(:user, :admin) }

  it "nega tutte le azioni per default" do
    expect(%i[index? show? create? new? update? edit? destroy?].map { |action| policy.public_send(action) })
      .to all(be(false))
  end

  it "non restituisce record nello scope per default" do
    expect(described_class::Scope.new(user, User).resolve).to be_empty
  end
end
