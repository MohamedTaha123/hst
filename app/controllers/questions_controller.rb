class QuestionsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_game_and_question

  def answer
    return head :forbidden unless @game.game_players.exists?(user: current_user)

    answer = @game.game_players.find_by(user: current_user).answers.build(
      question: @question,
      selected_index: params[:answer_index],
      correct: params[:answer_index].to_i == @question.correct_index
    )

    if answer.save
      # Move to next question or finish game
      if @game.current_question < @game.questions.count
        @game.update(current_question: @game.current_question + 1)
      else
        @game.update(status: :game_finished)
      end
    end

    redirect_to @game
  end

  private

  def set_game_and_question
    @game = Game.find(params[:game_id])
    @question = @game.questions.find(params[:id])
  end
end