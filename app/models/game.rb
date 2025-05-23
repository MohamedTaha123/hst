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
    tracks_with_lyrics = user.user_tracks.where.not(lyrics: [nil, ''])
    return if tracks_with_lyrics.count < 3

    tracks_with_lyrics.shuffle.take(10).each do |correct_track|
      lyric_snippet = extract_lyric_snippet(correct_track.lyrics)
      incorrect_tracks = tracks_with_lyrics.where.not(id: correct_track.id).sample(2)

      questions.create!(
        lyric_snippet: lyric_snippet,
        choices: [correct_track, *incorrect_tracks].map { |track| track.as_json(only: [:id, :name, :artist, :album, :image_url]) },
        correct_index: 0,
        user_track: correct_track,
      )
    end
     # Ensure the current_question index is valid
     self.update(current_question: 1) if self.current_question.nil? || self.current_question < 1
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

  def extract_lyric_snippet(lyrics)
    # Extract random 2-3 lines from anywhere in the lyrics
    lines = lyrics.split("\n").reject(&:blank?)
    start_index = rand([0, lines.size - 3].max) # Ensure we don't go out of bounds
    lines[start_index..(start_index + rand(1..2))].join("\n")
  end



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
