class GamesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_game, only: [:show]

  def new
  end

  def create
    @game = Game.new(mode: params[:mode])
    @game.game_players.build(user: current_user)

    # Get questions from the database
    @questions = Question.all
    # Assign questions to the game
    @game.questions = @questions.shuffle.first(10) # Adjust the number of questions yo

    if @game.save
      redirect_to @game
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    unless @game.game_players.exists?(user: current_user)
      redirect_to root_path, alert: 'You are not authorized to view this game.'
    end
  end

  private

  def set_game
    @game = Game.find(params[:id])
  end
end