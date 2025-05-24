class Avo::Resources::UserTrack < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: params[:q], m: "or").result(distinct: false) }
  # }
  
  def fields
    field :id, as: :id
    field :user_id, as: :number
    field :spotify_id, as: :text
    field :name, as: :text
    field :artist, as: :text
    field :album, as: :text
    field :preview_url, as: :text
    field :image_url, as: :text
    field :spotify_url, as: :text
    field :added_at, as: :date_time
    field :duration_ms, as: :number
    field :explicit, as: :boolean
    field :isrc, as: :text
    field :track_number, as: :number
    field :popularity, as: :number
    field :available_markets, as: :textarea
    field :lyrics, as: :textarea
    field :user, as: :belongs_to
  end
end
