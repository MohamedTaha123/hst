class Avo::Resources::Profile < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: params[:q], m: "or").result(distinct: false) }
  # }
  
  def fields
    field :id, as: :id
    field :user, as: :belongs_to
    field :short_description, as: :textarea
    field :soundcloud_link, as: :text
    field :deezer_link, as: :text
    field :spotify_link, as: :text
    field :instagram_link, as: :text
    field :twitter_link, as: :text
  end
end
