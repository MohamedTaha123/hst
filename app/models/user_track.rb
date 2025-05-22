class UserTrack < ApplicationRecord
  belongs_to :user

  validates :spotify_id, presence: true, uniqueness: { scope: :user_id }

  def self.create_from_spotify_track(user, track_data)
    create(
      user: user,
      spotify_id: track_data[:id],
      name: track_data[:name],
      artist: track_data[:artist],
      album: track_data[:album],
      image_url: track_data[:image],
      spotify_url: track_data[:spotify_url],
      duration_ms: track_data[:duration_ms],
      explicit: track_data[:explicit],
      available_markets: track_data[:available_markets]&.join(',')
    )
  rescue => e
    Rails.logger.error "Failed to create track: #{e.message}"
    nil
  end
end