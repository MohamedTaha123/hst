class Answer < ApplicationRecord
  belongs_to :question
  belongs_to :game_player
  belongs_to :user

  validates :timeout, inclusion: { in: [true, false] }
  validates :correct, inclusion: { in: [true, false] }, unless: :timeout?
  validates :selected_index, presence: true, unless: :timeout?

  def timeout?
    timeout == true
  end
end
