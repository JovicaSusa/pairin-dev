module Release
  # Sends the public board invite (#290) once to each adult with an open search
  # that's off the board, which is every search posted before it existed.
  # Each person is marked as they're queued, so a second run only reaches whoever
  # it missed. A limit sends one batch.
  class SendBoardInvite
    def self.open_searches_off_board(user)
      user.pair_requests.switched_on.where(on_public_board: false).where.missing(:partnership)
    end

    def recipients
      User
        .adults
        .where.not(confirmed_at: nil)
        .where(suspended_at: nil, announcements_opted_out_at: nil, board_invite_sent_at: nil)
        .where(id: PairRequest.switched_on.where(on_public_board: false).where.missing(:partnership).select(:user_id))
    end

    def sent_count
      User.where.not(board_invite_sent_at: nil).count
    end

    def send_all(limit: nil)
      recipients.limit(limit).find_each do |user|
        LaunchMailer.with(user:).board_invite.deliver_later
        user.update_columns(board_invite_sent_at: Time.current)
      end
    end
  end
end
