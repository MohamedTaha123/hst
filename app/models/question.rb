class Question < ApplicationRecord
  belongs_to :game
  belongs_to :user_track
  has_many :answers
  
  def correct_answer
    choices[correct_index]
  end

  def track_choices
    [user_track] + UserTrack.where.not(id: user_track_id).sample(2)
  end

  def self.create_from_lyrics(user_track)
    # Remove any introductory text before the first [section]
    clean_lyrics = user_track.lyrics.gsub(/^.*?(\[)/, '\1')
    
    # Extract verses and bridges only
    parts = clean_lyrics.split(/\n\n(?=\[(?:Verse|Bridge)\])/)
    
    # Filter out non-verse/bridge sections and empty parts
    parts.select do |part|
      part.match?(/^\[(Verse|Bridge)\]/) && 
      part.gsub(/^\[.*?\]\n/, '').strip.present?
    end.map do |part|
      # Remove section markers and clean up
      lyric_content = part.gsub(/^\[.*?\]\n/, '').strip
      
      create(
        user_track: user_track,
        lyric_snippet: lyric_content
      )
    end
  end

  def tracks
    [user_track]
  end
  private

  def self.generate_choices(lyric_part)
    return [] unless lyric_part.present?

    # Get all lyrics from user tracks that aren't empty
    all_lyrics = UserTrack.where.not(lyrics: [nil, '']).pluck(:lyrics)
    return [lyric_part.strip] if all_lyrics.empty?

    # Extract individual lines from all lyrics
    all_lines = all_lyrics.flat_map { |lyrics| lyrics.split("\n").reject(&:blank?) }.uniq

    # Remove current lyric part and get available lines
    available_lines = (all_lines - [lyric_part.strip])

    # Get exactly 2 random incorrect lines
    incorrect_lines = available_lines.sample(2)

    # Combine with the correct answer and shuffle
    ([lyric_part.strip] + incorrect_lines).shuffle
  rescue => e
    Rails.logger.error "Failed to generate choices: #{e.message}"
    [lyric_part.strip] # Always return at least the correct answer
  end

  def self.create_from_shuffled_tracks(user, limit=10)
    # Get shuffled tracks with lyrics
    tracks = user.user_tracks.where.not(lyrics: [nil, '']).shuffle

    # Create questions from each track until we reach the limit
    questions = []
    tracks.each do |track|
      break if questions.size >= limit
      questions += create_from_lyrics(track)
    end

    questions.first(limit) # Ensure we don't exceed the limit
  end


end
