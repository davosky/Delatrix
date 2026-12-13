require "rails_helper"

RSpec.describe JailSummary do
  it "è valido con la factory" do
    expect(build(:jail_summary)).to be_valid
  end

  it "non accetta la stessa jail due volte nello stesso log" do
    existing = create(:jail_summary)
    expect(build(:jail_summary, log_mail: existing.log_mail)).not_to be_valid
  end

  it "non accetta conteggi negativi" do
    expect(build(:jail_summary, attempts: -1)).not_to be_valid
  end

  it "viene eliminato insieme al log" do
    jail = create(:jail_summary)
    expect { jail.log_mail.destroy }.to change(described_class, :count).by(-1)
  end
end
