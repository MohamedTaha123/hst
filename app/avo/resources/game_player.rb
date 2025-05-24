class Avo::Resources::GamePlayer < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: params[:q], m: "or").result(distinct: false) }
  # }
  
  def fields
    field :id, as: :id
    field :user_id, as: :number
    field :game_id, as: :number
    field :score, as: :number
    field :user, as: :belongs_to
    field :game, as: :belongs_to
    field :answers, as: :has_many
  end
end
