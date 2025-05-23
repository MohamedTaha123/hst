class AddUserIdToGames < ActiveRecord::Migration[8.0]
  def change
    add_column :games, :user_id, :integer
  end
end
