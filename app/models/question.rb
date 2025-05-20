class Question < ApplicationRecord
  belongs_to :game
  def correct_answer
    choices[correct_index]
  end
end
