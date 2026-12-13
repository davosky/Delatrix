require "rails_helper"
require "rake"

RSpec.describe "log_mails rake tasks" do
  before(:all) { Rails.application.load_tasks if Rake::Task.tasks.empty? }

  let(:task) { Rake::Task[task_name] }

  after { task.reenable }

  describe "log_mails:fetch" do
    let(:task_name) { "log_mails:fetch" }

    it "scarica la posta" do
      allow(LogMailFetcher).to receive(:call)
      task.invoke
      expect(LogMailFetcher).to have_received(:call)
    end
  end

  describe "log_mails:summarize" do
    let(:task_name) { "log_mails:summarize" }
    let!(:without_summary) do
      create(:log_mail, content: "2026-12-13 03:49:29,525 fail2ban.filter [982]: INFO    [sshd] Found 203.0.113.5 - x\n")
    end
    let!(:with_summary) { create(:jail_summary, name: "recidive").log_mail }

    it "crea il riassunto dei log che non ce l'hanno" do
      task.invoke
      expect(without_summary.jail_summaries.pluck(:name, :attempts)).to eq([ [ "sshd", 1 ] ])
    end

    it "non tocca i log che hanno già il riassunto" do
      task.invoke
      expect(with_summary.jail_summaries.pluck(:name)).to eq([ "recidive" ])
    end
  end
end
