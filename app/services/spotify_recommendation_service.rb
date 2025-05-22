require 'rest-client'
require 'json'

class SpotifyRecommendationService
  def initialize(track_id:)
    @track_id = track_id
    @access_token = fetch_access_token
    Rails.logger.info("Access Token: #{@access_token}")  # Log the token for debugging
  end


  def fetch_recommendations
    url = "https://api.spotify.com/v1/recommendations"
    params = {
      seed_tracks: @track_id,
      limit: 3
    }

    headers = {
      'Authorization' => "Bearer #{@access_token}",
      'Content-Type' => 'application/json'
    }

    Rails.logger.info("Making request with headers: #{headers}")

    begin
      response = RestClient.get(url, { params: params, headers: headers })
      Rails.logger.info("Spotify API Response: #{response.body}")

      recommendations = JSON.parse(response.body)

      if recommendations['tracks'].empty?
        Rails.logger.error("No recommendations found for track ID: #{@track_id}")
        return []
      end

      recommendations['tracks'].map do |track|
        {
          name: track['name'],
          artist: track['artists'].map { |a| a['name'] }.join(', '),
          album: track['album']['name'],
          preview_url: track['preview_url'],
          image: track['album']['images'].first['url'],
          spotify_url: track['external_urls']['spotify']
        }
      end
    rescue RestClient::ExceptionWithResponse => e
      Rails.logger.error("Spotify API Error fetching recommendations: #{e.response}")
      return []
    end
  end



  private

  def fetch_access_token
    client_id = ENV['SPOTIFY_CLIENT_ID']
    client_secret = ENV['SPOTIFY_CLIENT_SECRET']
    auth_header = Base64.strict_encode64("#{client_id}:#{client_secret}")

    headers = {
      'Authorization' => "Basic #{auth_header}",
      'Content-Type' => 'application/x-www-form-urlencoded'
    }

    response = RestClient.post('https://accounts.spotify.com/api/token',
                               { grant_type: 'client_credentials' },
                               headers)

    parsed_response = JSON.parse(response.body)
    parsed_response['access_token']
  rescue RestClient::ExceptionWithResponse => e
    Rails.logger.error("Spotify API Error fetching access token: #{e.response}")
    raise "Failed to authenticate with Spotify"
  end
end
