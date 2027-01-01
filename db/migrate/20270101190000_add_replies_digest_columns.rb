class AddRepliesDigestColumns < ActiveRecord::Migration[7.2]
  def change
    # "Daily replies": the digest of new replies in Learned & hard parts.
    add_column :users, :replies_opted_out_at, :datetime
    # Where an activity entry leads, for entries about something on a page.
    add_column :activities, :url, :string
  end
end
