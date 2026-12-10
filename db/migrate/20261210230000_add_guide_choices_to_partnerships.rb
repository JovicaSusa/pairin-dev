class AddGuideChoicesToPartnerships < ActiveRecord::Migration[7.1]
  # Each partner's own choice about the "How to start" card: { "<user id>" => "open" | "hidden" }.
  # No entry means the default: open in week 1, collapsed after.
  def change
    add_column :partnerships, :guide_choices, :jsonb, null: false, default: {}
  end
end
