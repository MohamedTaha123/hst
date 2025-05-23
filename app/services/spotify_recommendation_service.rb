require 'rspotify'

class SpotifyRecommendationService
  def initialize(user)
    @user = user
  end

  def fetch_recommendations
    return [] unless @user.spotify_hash.present?

    begin
      spotify_user = RSpotify::User.new(
        @user.spotify_hash.is_a?(String) ? JSON.parse(@user.spotify_hash) : @user.spotify_hash
      )

      # Get user's top tracks or saved tracks as seed
      seed_tracks = spotify_user.saved_tracks(limit: 5).map(&:id)
      return [] if seed_tracks.empty?

      recommendations = RSpotify::Recommendations.generate(seed_tracks: seed_tracks)
      
      recommendations.tracks.map do |track|
        {
          name: track.name,
          artists: track.artists.map(&:name).join(', '),
          preview_url: track.preview_url,
          spotify_url: track.external_urls['spotify'],
          album_image: track.album.images.dig(0, 'url'),
          duration_ms: track.duration_ms,
          explicit: track.explicit
        }
      end
    rescue StandardError => e
      Rails.logger.error("Spotify Recommendation Error: #{e.message}")
      []
    end
  end
end
