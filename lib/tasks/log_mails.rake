namespace :log_mails do
  desc "Download unread log report emails and save them as LogMail"
  task fetch: :environment do
    LogMailFetcher.call
  end

  desc "Compute the jail summary of log mails imported before it existed"
  task summarize: :environment do
    LogMail.where.missing(:jail_summaries).find_each do |log_mail|
      log_mail.jail_summaries.create!(Fail2banSummary.call(log_mail.content).map(&:to_h))
    end
  end
end
