# The public board of open searches (#290). Searches posted before it start
# off the board, since their owners never agreed to it; new ones start on.
class AddOnPublicBoardToPairRequests < ActiveRecord::Migration[7.2]
  def change
    add_column :pair_requests, :on_public_board, :boolean, default: false, null: false
    change_column_default :pair_requests, :on_public_board, from: false, to: true

    # Who has had the one email asking them to put their searches on the board.
    add_column :users, :board_invite_sent_at, :datetime
  end
end
