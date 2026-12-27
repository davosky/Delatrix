require "rails_helper"

RSpec.describe LogMailFetchJob do
  it "scarica la posta" do
    allow(LogMailFetcher).to receive(:call)
    described_class.perform_now
    expect(LogMailFetcher).to have_received(:call)
  end

  describe ".status" do
    let(:job) { described_class.new }

    before { allow(Rails).to receive(:cache).and_return(ActiveSupport::Cache::MemoryStore.new) }

    it "è in corso finché il job non finisce" do
      expect(described_class.status(job.job_id)).to eq("running")
    end

    it "è completato dopo lo scarico" do
      allow(LogMailFetcher).to receive(:call)
      job.perform_now
      expect(described_class.status(job.job_id)).to eq("done")
    end

    it "è fallito, e l'errore viene propagato, se la casella non risponde" do
      allow(LogMailFetcher).to receive(:call).and_raise(Errno::ECONNREFUSED)
      expect { job.perform_now }.to raise_error(Errno::ECONNREFUSED)
      expect(described_class.status(job.job_id)).to eq("failed")
    end
  end
end
