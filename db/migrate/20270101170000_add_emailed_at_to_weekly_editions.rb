class AddEmailedAtToWeeklyEditions < ActiveRecord::Migration[7.2]
  def change
    # When the Monday email went out, so publishing never sends it twice.
    add_column :weekly_editions, :emailed_at, :datetime
  end
end
