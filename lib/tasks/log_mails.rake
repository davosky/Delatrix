namespace :log_mails do
  desc "Download unread log report emails and save them as LogMail"
  task fetch: :environment do
    LogMailFetcher.call
  end
end
