class AddFieldsToUserTracks < ActiveRecord::Migration[8.0]
  def change
    add_column :user_tracks, :duration_ms, :integer
    add_column :user_tracks, :explicit, :boolean
    add_column :user_tracks, :isrc, :string
    add_column :user_tracks, :track_number, :integer
    add_column :user_tracks, :popularity, :integer
    add_column :user_tracks, :available_markets, :text
  end
end
