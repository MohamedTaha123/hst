class Game < ApplicationRecord
  has_many :game_players
  has_many :users, through: :game_players
  belongs_to :user, optional: true  # Add this line
  has_many :questions
  has_many :answers, through: :questions
  enum :mode, { solo_mode: 0, versus_random_mode: 1, versus_custom_mode: 2 }, prefix: true
  enum :status, { game_waiting: 0, game_in_progress: 1, game_finished: 2 }, prefix: true
  attribute :total_time_remaining, :integer, default: 20
  
  def consume_time(seconds_used)
    update(total_time_remaining: [total_time_remaining - seconds_used, 0].max)
  end
  
  after_create :initialize_game_content

  def current_question
    self[:current_question] || 1
  end

  def create_sample_questions
    # Get all available user tracks with lyrics
    tracks_with_lyrics = UserTrack.where.not(lyrics: [nil, '']).order('RANDOM()')

    Game.transaction do
      # Create game player first and ensure it's committed
      if user.present? && game_players.empty?
        game_players.create!(user: user)
      end

      if tracks_with_lyrics.empty?
        # Fallback to sample lyrics if no tracks available
        sample_lyrics = "[Verse] Sample verse line\n[Chorus] Sample chorus line\n[Bridge] Sample bridge line"
        create_questions_from_lyrics(sample_lyrics)
      else
        # Use lyrics from random tracks to create 10 questions
        tracks_with_lyrics.each do |track|
          create_questions_from_lyrics(track.lyrics, track)
          break if questions.count >= 10 # Stop when we have 10 questions
        end
      end
    end
  end

  def advance_to_next_question
    next_question = current_question + 1
    
    # Always move to next question or finish the game
    if next_question <= questions.count
      update!(current_question: next_question, status: :game_in_progress)
    else
      calculate_scores
      update!(status: :game_finished)
    end
  end

  private

  def calculate_scores
    game_players.each do |player|
      correct_answers = player.answers.joins(:question).where('questions.correct_index = answers.selected_index').count
      player.update!(score: correct_answers)
    end
  end

  def create_questions_from_lyrics(lyrics, user_track = nil)
    return if lyrics.blank?
    
    # Split lyrics into sections and clean them
    parts = lyrics.split(/\n\n(?=\[(?:Verse|Bridge)\])/).select do |part|
      part.match?(/^\[(Verse|Bridge)\]/) && 
      part.gsub(/^\[.*?\]\n/, '').strip.present?
    end

    parts.each do |part|
      # Clean up the lyric content
      lyric_content = part.gsub(/^\[.*?\]\n/, '').strip
      next if lyric_content.blank? || lyric_content.length < 10

      begin
        question = questions.create!(
          lyric_snippet: lyric_content,
          choices: [lyric_content], # Start with the correct answer
          correct_index: 0,
          user_track: user_track
        )

        # Create answers for players
        game_players.each do |player|
          player.answers.create!(
            question: question,
            selected_index: 0 # Default to correct answer for now
          )
        end
      rescue ActiveRecord::RecordInvalid => e
        Rails.logger.error("Failed to create question: #{e.message}")
        next
      end
    end
  end

  def initialize_game_content
    # Initialize current question
    update_column(:current_question, 1) if self[:current_question].nil?

    # Create a game player for the user first
    game_players.create!(user: user) if user.present?

    # Create sample questions after game player is created
    create_sample_questions
  end





end
