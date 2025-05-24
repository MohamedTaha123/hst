class Avo::Resources::Question < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: params[:q], m: "or").result(distinct: false) }
  # }
  
  def fields
    field :id, as: :id
    field :game_id, as: :number
    field :lyric_snippet, as: :text
    field :choices, as: :code
    field :correct_index, as: :number
    field :user_track_id, as: :number
    field :game, as: :belongs_to
    field :user_track, as: :belongs_to
    field :answers, as: :has_many
  end
end
