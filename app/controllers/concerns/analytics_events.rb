# PostHog events for the signup funnel. They're queued here once something
# has really happened (an account created, an email confirmed, a search
# posted), so bots and failed forms aren't counted, and sent from the browser
# on the next page: by layouts/_posthog on a full page load, or from the
# analyticsEvents prop on an Inertia visit (entrypoints/inertia.js).
module AnalyticsEvents
  extend ActiveSupport::Concern

  SESSION_KEY = :analytics_events

  included do
    inertia_share analyticsEvents: -> { take_analytics_events }
    helper_method :take_analytics_events
  end

  private

  # Never for under-18s, who aren't tracked at all. The user's ID goes with
  # the event so the browser can identify them first: after signup and after
  # confirming they aren't signed in yet, and the confirmation link may open
  # on another device.
  def track_event(name, properties = {}, user: current_user)
    return if user&.minor?

    (session[SESSION_KEY] ||= []) << {
      "id" => SecureRandom.uuid, "name" => name, "properties" => properties.compact.stringify_keys, "user_id" => user&.id&.to_s
    }
  end

  def take_analytics_events
    session.delete(SESSION_KEY) || []
  end
end
