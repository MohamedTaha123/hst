class GamesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_game, only: [:show]
  before_action :authorize_game_access, only: [:show]

  def new
  end

  def create
    @game = Game.new(game_params)
    @game.user = current_user

    # First check if we have tracks with lyrics
    unless current_user.user_tracks.where.not(lyrics: [nil, '']).exists?
      redirect_to root_path, alert: "No tracks with lyrics found!"
      return
    end

    if @game.save
      begin
        @game.create_sample_questions
        redirect_to @game
      rescue => e
        Rails.logger.error "Failed to create questions: #{e.message}"
        redirect_to @game, alert: "Game created but questions failed: #{e.message}"
      end
    else
      render :new, status: :unprocessable_entity
    end
  rescue => e
    Rails.logger.error "Failed to create game: #{e.message}"
    redirect_to new_game_path, alert: "Could not create game: #{e.message}"
  end


  def show
    @game = Game.find(params[:id])
    @game.start_timeout

    if @game.check_timeout
      redirect_to game_stats_game_path(@game), alert: "Time's up! Game finished."
    else
      @current_question = @game.questions[@game.current_question - 1] if @game.questions.any?
    end
  end

  def stats
    @games = current_user.games.includes(:questions, :answers).order(created_at: :desc)
    @total_games = @games.count
    @correct_answers = current_user.answers.where(correct: true).count
    @average_score = (@correct_answers.to_f / (@total_games * 10)) * 100 rescue 0

    respond_to do |format|
      format.html
      format.json { render json: { stats: @games } }
    end
  end

  def game_stats
    @game = Game.find(params[:id])
    @player = @game.game_players.first
    @correct_answers = @player.answers.where(correct: true).count
    @total_questions = @game.questions.count
  end

  private

  def game_params
    params.require(:game).permit(:mode, :status, :current_question)
  end

  def set_game
    @game = Game.find(params[:id])
  end


  private

  def authorize_game_access
    if @game.mode_solo_mode?
      redirect_to root_path, alert: 'Unauthorized' unless @game.user == current_user
    else
      redirect_to root_path, alert: 'Unauthorized' unless @game.game_players.exists?(user: current_user)
    end
  end
end