class Game < ApplicationRecord
  has_many :game_players
  has_many :users, through: :game_players
  belongs_to :user, optional: true
  has_many :questions
  has_many :answers, through: :questions
  enum :mode, { solo_mode: 0, versus_random_mode: 1, versus_custom_mode: 2 }, prefix: true
  enum :status, { game_waiting: 0, game_in_progress: 1, game_finished: 2 }, prefix: true
  attribute :total_time_remaining, :integer, default: 120

  def finished?
    status_game_finished?
  end
  
  def game_finished?
    finished? || (timeout_started_at && Time.current - timeout_started_at > 120.seconds)
  end
  
  def mark_as_finished
    update(status: :game_finished)
  end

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

      # Shuffle the choices and find the new correct index
      choices = [correct_track, *incorrect_tracks].shuffle
      correct_index = choices.index(correct_track)

      questions.create!(
        lyric_snippet: lyric_snippet,
        choices: choices.map { |track| track.as_json(only: [:id, :name, :artist, :album, :image_url]) },
        correct_index: correct_index,
        user_track: correct_track,
      )
    end
    self.update(current_question: 1) if self.current_question.nil? || self.current_question < 1
  end

  def advance_to_next_question
    next_question = current_question + 1

    if next_question <= questions.count
      update!(current_question: next_question, status: :game_in_progress)
    else
      calculate_scores
      update!(status: :game_finished)
    end
  end

  def total_time_remaining
    return 0 if game_finished?
    [120 - (Time.current - created_at).to_i, 0].max
  end

  def start_timeout
    update(timeout_started_at: Time.current) unless timeout_started_at
  end

  def check_timeout
    return false unless timeout_started_at

    if Time.current - timeout_started_at > 120.seconds
      update(status: :game_finished)
      true
    else
      false
    end
  end
  private

  def extract_lyric_snippet(lyrics)
    lines = lyrics.split("\n").reject(&:blank?)
    start_index = rand([0, lines.size - 3].max)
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

    parts = lyrics.split(/\n\n(?=\[(?:Verse|Bridge)\])/).select do |part|
      part.match?(/^\[(Verse|Bridge)\]/) &&
      part.gsub(/^\[.*?\]\n/, '').strip.present?
    end

    parts.each do |part|
      lyric_content = part.gsub(/^\[.*?\]\n/, '').strip
      next if lyric_content.blank? || lyric_content.length < 10

      begin
        question = questions.create!(
          lyric_snippet: lyric_content,
          choices: [lyric_content],
          correct_index: 0,
          user_track: user_track
        )

        game_players.each do |player|
          player.answers.create!(
            question: question,
            selected_index: 0
          )
        end
      rescue ActiveRecord::RecordInvalid => e
        Rails.logger.error("Failed to create question: #{e.message}")
        next
      end
    end
  end

  def initialize_game_content
    update_column(:current_question, 1) if self[:current_question].nil?
    game_players.create!(user: user) if user.present?
    create_sample_questions
  end
end
