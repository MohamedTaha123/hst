class Game < ApplicationRecord
  has_many :game_players
  has_many :users, through: :game_players
  has_many :questions

  enum :mode, { solo_mode: 0, versus_random_mode: 1, versus_custom_mode: 2 }, prefix: true
  enum :status, { game_waiting: 0, game_in_progress: 1, game_finished: 2 }, prefix: true

  after_create :initialize_current_question

  def current_question
    self[:current_question] || 1
  end

  private

  def initialize_current_question
    update_column(:current_question, 1) if self[:current_question].nil?
  end
end
