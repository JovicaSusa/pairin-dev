# The one email to existing users at the soft launch, in the founder's voice.
class LaunchMailer < ApplicationMailer
  include Unsubscribable

  layout false

  def announcement
    @user = params[:user]
    @paused_searches = @user.pair_requests.where.not(paused_at: nil).order(created_at: :desc).to_a
    @has_on_search = @user.pair_requests.switched_on.exists?
    @action_url = @paused_searches.any? || @has_on_search ? users_pair_requests_url : onboarding_url
    # What the one-time steps on first sign-in will ask this user for.
    @first_sign_in = [("name" if @user.name.blank?), ("date of birth" if @user.date_of_birth.blank?)].compact
    allow_unsubscribe(@user, "announcements")

    mail(to: @user.email, reply_to: "hello@pairin.dev", subject: "Pairin works differently now")
  end

  # Once, to owners of open searches posted before the public board (#290),
  # which start off it. Nothing changes unless they turn it on.
  def board_invite
    @user = params[:user]
    @searches = Release::SendBoardInvite.open_searches_off_board(@user).order(created_at: :desc).to_a
    allow_unsubscribe(@user, "announcements")

    mail(to: @user.email, reply_to: "hello@pairin.dev", subject: "Want your search on Pairin's new public board?")
  end
end
