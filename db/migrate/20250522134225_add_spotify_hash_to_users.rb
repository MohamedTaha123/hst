class AddSpotifyHashToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :spotify_hash, :text
  end
end
