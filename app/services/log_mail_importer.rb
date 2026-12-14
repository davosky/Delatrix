# Turns a log report email into a LogMail, with its per-jail summary (JailSummary).
# Subject format: "fail2ban - 88.41.156.158 - host.example.net - 13-12-2026: fail2ban.log"
class LogMailImporter
  SUBJECT = /\A.+? - (?<ip>\S+) - (?<fqdn>\S+) - (?<date>\d{2}-\d{2}-\d{4})/

  def self.call(mail) = new(mail).call

  def initialize(mail)
    @mail = mail
  end

  # Returns the LogMail (already imported, new, or invalid), or nil if the mail is not a log report.
  def call
    fields = SUBJECT.match(@mail.subject.to_s)
    return unless fields && content.present?

    LogMail.find_by(message_id: @mail.message_id) || create_log_mail(fields)
  rescue Date::Error
    nil
  end

  private

  # Saves the LogMail and its jail summaries in one transaction.
  def create_log_mail(fields)
    log_mail = LogMail.new(attributes(fields))
    log_mail.jail_summaries.build(Fail2banSummary.call(content).map(&:to_h))
    log_mail.save
    log_mail
  end

  def attributes(fields)
    {
      message_id: @mail.message_id, server_ip: ip_address(fields[:ip]), server_fqdn: fields[:fqdn],
      log_date: Date.strptime(fields[:date], "%d-%m-%Y"), content: content,
      # ponytail: max+1 is racy, fine while one fetcher runs at a time; the unique index catches collisions
      log_code: LogMail.maximum(:log_code).to_i + 1
    }
  end

  # Nil when the subject carries no IP, e.g. "ip-sconosciuto" from a server that could not detect it.
  def ip_address(text)
    IPAddr.new(text)
    text
  rescue IPAddr::InvalidAddressError
    nil
  end

  # All attachments as UTF-8 text; PostgreSQL text columns reject NUL bytes.
  def content
    @content ||= @mail.attachments.map { |file| file.decoded.dup.force_encoding("UTF-8").scrub.delete("\u0000") }.join("\n")
  end
end
