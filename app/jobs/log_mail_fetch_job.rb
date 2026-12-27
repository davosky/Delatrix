class LogMailFetchJob < ApplicationJob
  queue_as :default

  # "running", "done" or "failed". An unknown or expired id counts as running: the page stops asking by itself.
  def self.status(job_id) = Rails.cache.read("log_mail_fetch/#{job_id}") || "running"

  def perform
    LogMailFetcher.call
    save_status("done")
  rescue StandardError
    save_status("failed")
    raise
  end

  private

  def save_status(status) = Rails.cache.write("log_mail_fetch/#{job_id}", status, expires_in: 10.minutes)
end
