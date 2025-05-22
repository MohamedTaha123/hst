class AddSpotifyTokensToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :spotify_token, :string
    add_column :users, :spotify_refresh_token, :string
  end
end
