class Avo::Resources::User < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: params[:q], m: "or").result(distinct: false) }
  # }
  
  def fields
    field :id, as: :id
    field :email, as: :text
    field :provider, as: :text
    field :uid, as: :text
    field :name, as: :text
    field :image_url, as: :text
    field :spotify_token, as: :text
    field :spotify_refresh_token, as: :text
    field :spotify_hash, as: :textarea
    field :game_players, as: :has_many
    field :games, as: :has_many, through: :game_players
    field :answers, as: :has_many
    field :questions, as: :has_many, through: :answers
    field :user_tracks, as: :has_many
  end
end
