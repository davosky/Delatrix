require "rails_helper"

RSpec.describe LogMailFetchJob do
  it "scarica la posta" do
    allow(LogMailFetcher).to receive(:call)
    described_class.perform_now
    expect(LogMailFetcher).to have_received(:call)
  end
end
