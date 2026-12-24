class LaunchMailerPreview < ActionMailer::Preview
  def announcement
    LaunchMailer.with(user: User.first).announcement
  end

  def board_invite
    LaunchMailer.with(user: User.first).board_invite
  end
end
