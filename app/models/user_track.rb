class UserTrack < ApplicationRecord
  belongs_to :user

  validates :spotify_id, presence: true, uniqueness: { scope: :user_id }
  after_create :fetch_lyrics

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

  def fetch_lyrics
    return lyrics if lyrics.present?

    service = GeniusLyricsService.new(
      artist: artist,
      title: name,
      access_token: ENV['GENIUS_ACCESS_TOKEN']
    )

    update(lyrics: service.fetch_lyrics)
    lyrics
  rescue => e
    Rails.logger.error "Failed to fetch lyrics: #{e.message}"
    nil
  end
end