class AddLyricsToUserTracks < ActiveRecord::Migration[8.0]
  def change
    add_column :user_tracks, :lyrics, :text
  end
end
