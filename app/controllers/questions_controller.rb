class QuestionsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_game_and_question
  before_action :current_game_player, only: [:answer]

  def answer
    if @game.total_time_remaining <= 0
      @game.update(status: :game_finished)
      return redirect_to game_path(@game), notice: 'Time expired! Game completed.'
    end
    
    # Calculate time used for this answer
    time_used = params[:time_used].to_i || 0
    @game.consume_time(time_used)
    
    # Skip timeout processing if game is already completed
    return redirect_to game_path(@game) if @game.status == 'game_finished'

    if params[:timeout]
      @question.answers.create!(
        game_player: current_game_player,
        user: current_user,
        timeout: true,
        correct: false,
        selected_index: nil
      )
      @game.advance_to_next_question
      return redirect_to game_path(@game)
    else
      correct = @question.user_track_id == params[:selected_track_id].to_i
      @question.answers.create!(
        game_player: current_game_player,
        user: current_user,
        correct: correct,
        selected_index: params[:selected_index].to_i,
        timeout: false
      )

      message = correct ? 'Correct!' : 'Incorrect'
      notice = @game.advance_to_next_question ? "#{message} Next question." : 'Game completed.'
      return redirect_to game_path(@game), notice: notice
    end

    @game.advance_to_next_question
    return redirect_to game_path(@game)
  rescue ActiveRecord::RecordInvalid => e
    flash[:alert] = "Could not save answer: #{e.message}"
    return redirect_to game_path(@game)
  end

  private

  def current_game_player
    @current_game_player ||= GamePlayer.find_by(
      game: @game,
      user: current_user
    )
  end

  def set_game_and_question
    @game = Game.find(params[:game_id])
    @question = @game.questions.find(params[:id])
    @tracks = [@question.user_track] +
              UserTrack.where.not(id: @question.user_track_id).sample(2)
    @tracks.shuffle!
  end
end
