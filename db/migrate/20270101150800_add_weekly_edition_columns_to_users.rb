class AddWeeklyEditionColumnsToUsers < ActiveRecord::Migration[7.2]
  def change
    # "Learned & hard parts": its own unsubscribe, and when the Friday ask last went out.
    add_column :users, :weekly_opted_out_at, :datetime
    add_column :users, :weekly_ask_sent_at, :datetime
  end
end
