class AddKindToPairRequests < ActiveRecord::Migration[7.1]
  # What kind of partner a search is for. Existing searches become learning
  # partner searches through the default.
  def change
    add_column :pair_requests, :kind, :string, null: false, default: "learning"
  end
end
