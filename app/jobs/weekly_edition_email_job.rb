# Sends the Monday "Learned & hard parts" email when an edition is published:
# to everyone the Friday ask goes to, once per edition.
class WeeklyEditionEmailJob < ApplicationJob
  queue_as :default

  def perform(edition)
    return unless edition.published? && edition.claim_email!

    WeeklyEditionAsk.audience.find_each do |user|
      WeeklyEditionMailer.with(user:, edition:).edition.deliver_later
    end
  end
end
