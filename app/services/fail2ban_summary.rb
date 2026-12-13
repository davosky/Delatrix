# Summarises a fail2ban.log per jail: attack attempts ("Found"), banned and unbanned IPs, most persistent IP.
class Fail2banSummary
  LINE = /\[(?<jail>[^\]]+)\] (?<event>Found|Ban|Unban) (?<ip>[0-9a-fA-F.:]+)/
  Jail = Data.define(:name, :attempts, :banned, :unbanned, :top_ip, :top_ip_attempts)

  def self.call(content) = new(content).call

  def initialize(content)
    @events = content.to_s.each_line.filter_map { |line| LINE.match(line) }.group_by { |event| event[:jail] }
  end

  # Jails sorted by name.
  def call = @events.sort.map { |name, events| jail(name, events) }

  private

  def jail(name, events)
    found = ips(events, "Found")
    top_ip, top_ip_attempts = found.tally.max_by { |_ip, count| count }
    Jail.new(name: name, attempts: found.size, banned: ips(events, "Ban").uniq.size,
             unbanned: ips(events, "Unban").uniq.size, top_ip: top_ip, top_ip_attempts: top_ip_attempts.to_i)
  end

  def ips(events, type) = events.select { |event| event[:event] == type }.map { |event| event[:ip] }
end
