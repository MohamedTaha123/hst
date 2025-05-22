class SpotifySavedTracksService
  def initialize(user)
    @user = user
  end

  def fetch_saved_tracks
    return [] unless @user.spotify_hash.present?

    begin
      spotify_user = RSpotify::User.new(
        @user.spotify_hash.is_a?(String) ? JSON.parse(@user.spotify_hash) : @user.spotify_hash
      )

      saved_tracks = spotify_user.saved_tracks(limit: 20)
      Rails.logger.info "Spotify returned #{saved_tracks.count} tracks"

      @user.user_tracks.destroy_all

      saved_tracks.each do |saved_track|
        begin
          track = saved_track
          artist_names = track.artists.map(&:name).join(', ')
          Rails.logger.info "Processing track: #{track.name}, Artist(s): #{artist_names}"

          # Safely access nested properties
          album = track.album
          Rails.logger.info "Album: #{album&.name}"

          available_markets = track.available_markets || []
          Rails.logger.info "Available Markets: #{available_markets.join(', ')}"
          Rails.logger.info "image: #{album&.images&.first&.dig('url')}"
          Rails.logger.info "spotify_url: #{track&.external_urls&.dig('spotify')}"

          Rails.logger.info "duration_ms: #{track.duration_ms}"
          Rails.logger.info "explicit: #{track.explicit}"


          @user.user_tracks.create!(
            spotify_id: track.id,
            name: track.name,
            artist: artist_names,
            album: album&.name || "Unknown Album",  # Handle missing album
            duration_ms: track.duration_ms,
            explicit: track.explicit,
            image_url: album&.images&.first&.dig('url'),  # Safe navigation
            available_markets: available_markets.join(', ')  # Handle nil
          )
        rescue => e
          Rails.logger.error "Error processing track: #{e.message}. Track: #{track&.name}, Artist(s): #{artist_names}"
        end
      end

      @user.user_tracks.order(:added_at)
    rescue => e
      Rails.logger.error "Error fetching Spotify tracks: #{e.message}"
      []
    end
  end
end