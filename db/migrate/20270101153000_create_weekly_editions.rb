class CreateWeeklyEditions < ActiveRecord::Migration[7.2]
  def change
    # Who can open the admin pages. Set by hand from the console.
    add_column :users, :admin, :boolean, default: false, null: false

    # "Learned & hard parts": one edition per week, one post per person in it.
    create_table :weekly_editions do |t|
      t.integer :number, null: false
      t.datetime :published_at
      t.timestamps
    end
    add_index :weekly_editions, :number, unique: true

    create_table :weekly_posts do |t|
      t.references :weekly_edition, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :learned
      t.text :hard
      t.timestamps
    end
    add_index :weekly_posts, [:weekly_edition_id, :user_id], unique: true
  end
end
