class Avo::Resources::Answer < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: params[:q], m: "or").result(distinct: false) }
  # }
  
  def fields
    field :id, as: :id
    field :question_id, as: :number
    field :game_player_id, as: :number
    field :selected_index, as: :number
    field :correct, as: :boolean
    field :user_id, as: :number
    field :timeout, as: :boolean
    field :question, as: :belongs_to
    field :game_player, as: :belongs_to
    field :user, as: :belongs_to
  end
end
