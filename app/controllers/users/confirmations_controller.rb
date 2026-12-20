# frozen_string_literal: true

# Devise's confirmations, plus the email_confirmed funnel event.
class Users::ConfirmationsController < Devise::ConfirmationsController
  def show
    super do |user|
      track_event("email_confirmed", {}, user:) if user.errors.empty?
    end
  end
end
