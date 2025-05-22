class CreateUserTracks < ActiveRecord::Migration[8.0]
  def change
    create_table :user_tracks do |t|
      t.references :user, null: false, foreign_key: true
      t.string :spotify_id
      t.string :name
      t.string :artist
      t.string :album
      t.string :preview_url
      t.string :image_url
      t.string :spotify_url
      t.datetime :added_at

      t.timestamps
    end
  end
end
