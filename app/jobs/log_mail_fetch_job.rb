class LogMailFetchJob < ApplicationJob
  queue_as :default

  def perform = LogMailFetcher.call
end
