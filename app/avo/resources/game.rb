class Avo::Resources::Game < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: params[:q], m: "or").result(distinct: false) }
  # }
  
  def fields
    field :id, as: :id
    field :mode, as: :select, enum: ::Game.modes
    field :status, as: :select, enum: ::Game.statuses
    field :current_question, as: :number
    field :user_id, as: :number
    field :game_players, as: :has_many
    field :users, as: :has_many, through: :game_players
    field :user, as: :belongs_to
    field :questions, as: :has_many
    field :answers, as: :has_many, through: :questions
  end
end
