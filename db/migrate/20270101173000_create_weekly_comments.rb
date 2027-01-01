class CreateWeeklyComments < ActiveRecord::Migration[7.2]
  def change
    # Replies to a post in a "Learned & hard parts" edition. Flat, no threads.
    create_table :weekly_comments do |t|
      t.references :weekly_post, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :body, null: false
      t.timestamps
    end
    add_index :weekly_comments, [:weekly_post_id, :created_at]
  end
end
