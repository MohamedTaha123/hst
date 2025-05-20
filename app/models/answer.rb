class Answer < ApplicationRecord
  belongs_to :question
  belongs_to :game_player


  before_save :check_correctness

  private

  def check_correctness
    self.correct = selected_index == question.correct_index
  end
end
