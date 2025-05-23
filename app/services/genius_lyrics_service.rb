require 'rest-client'
require 'json'
require 'nokogiri'
require 'open-uri'

class GeniusLyricsService
  GENIUS_API_BASE = 'https://api.genius.com'

  def initialize(artist:, title:, access_token:)
    @artist = artist
    @title = title
    @access_token = access_token
  end

  def fetch_lyrics
    song_url = search_song
    return nil unless song_url

    scrape_lyrics(song_url)
  end

  private

  def search_song
    query = "#{@title} #{@artist}"
    response = RestClient.get(
      "#{GENIUS_API_BASE}/search",
      {
        params: { q: query },
        Authorization: "Bearer #{@access_token}"
      }
    )
    results = JSON.parse(response.body)
    hits = results.dig("response", "hits")

    match = hits.find do |hit|
      hit_title = hit.dig("result", "title")&.downcase
      hit_artist = hit.dig("result", "primary_artist", "name")&.downcase

      hit_title&.include?(@title.downcase) && hit_artist&.include?(@artist.downcase)
    end

    match&.dig("result", "url")
  end

  def scrape_lyrics(url)
    html = URI.open(url).read
    doc = Nokogiri::HTML(html)
    lyrics_container = doc.at('div[data-lyrics-container="true"]')
    return nil unless lyrics_container

    lyrics_container.search('br').each { |br| br.replace("\n") }
    lyrics = lyrics_container.text.strip
    lyrics.empty? ? nil : lyrics
  rescue => e
    Rails.logger.error "Lyrics scrape failed: #{e.message}"
    nil
  end
end
