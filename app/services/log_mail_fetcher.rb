require "net/imap"

# Downloads every log report email in the INBOX of the IMAP mailbox configured in .env (LOGMAIL_*)
# and, once saved, marks each one as read and moves it to the DONE_FOLDER mailbox.
# Read or unread does not matter: a mail opened in a mail client is imported too.
class LogMailFetcher
  DONE_FOLDER = "log_letti".freeze

  def self.call = new.call

  def call
    imap = connect
    imap.create(DONE_FOLDER) unless imap.list("", DONE_FOLDER)
    imap.select("INBOX")
    imap.uid_search([ "ALL" ]).each { |uid| import(imap, uid) }
  ensure
    imap&.disconnect
  end

  private

  # ponytail: SSL or plain only; add imap.starttls if a mailbox ever needs STARTTLS
  def connect
    ssl = ENV.fetch("LOGMAIL_CRYPT", "SSL").casecmp?("SSL")
    imap = Net::IMAP.new(ENV.fetch("LOGMAIL_IMAP"), port: ENV.fetch("LOGMAIL_PORT", 993).to_i, ssl: ssl)
    imap.login(ENV.fetch("LOGMAIL_USERNAME"), ENV.fetch("LOGMAIL_PASSWORD"))
    imap
  end

  # Mails that fail stay in the INBOX, so they are retried on the next run.
  def import(imap, uid)
    raw = imap.uid_fetch(uid, "BODY.PEEK[]").first.attr["BODY[]"]
    log_mail = LogMailImporter.call(Mail.new(raw))
    return archive(imap, uid) if log_mail&.persisted?

    reason = log_mail ? log_mail.errors.full_messages.to_sentence : "not a log report"
    Rails.logger.warn("LogMailFetcher: mail UID #{uid} skipped: #{reason}")
  end

  # ponytail: needs the IMAP MOVE extension; fall back to uid_copy + \Deleted + expunge if a server lacks it
  def archive(imap, uid)
    imap.uid_store(uid, "+FLAGS", [ :Seen ])
    imap.uid_move(uid, DONE_FOLDER)
  end
end
