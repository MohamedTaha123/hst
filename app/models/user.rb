class User < ApplicationRecord
  has_one :profile, dependent: :destroy

  after_create :create_profile

  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,:omniauthable, omniauth_providers: %i[spotify]

  has_many :game_players, dependent: :destroy
  has_many :games, through: :game_players
  has_many :answers,  dependent: :destroy
  has_many :questions, through: :answers
  has_many :user_tracks, dependent: :destroy

  def self.from_omniauth(auth)
    # Find or create user with safe navigation
    user = where(provider: auth.provider, uid: auth.uid).first_or_initialize

    begin
      spotify_user = RSpotify::User.new(auth)
      data = auth.extra['raw_info']

      user.assign_attributes(
        email: auth.info.email,
        password: Devise.friendly_token[0, 20],
        name: auth.info.name,
        image_url: data['images']&.first&.[]('url'),
        provider: auth.provider,
        uid: auth.uid,
        spotify_token: auth.credentials.token,
        spotify_refresh_token: auth.credentials.refresh_token,
        spotify_hash: spotify_user.to_hash.to_json
      )

      user.save!

      # Update tokens on every sign in
      user.update(
        spotify_hash: auth.to_hash,
        spotify_token: auth.credentials.token,
        spotify_refresh_token: auth.credentials.refresh_token
      )

      # Fetch tracks after sign in with error handling
      FetchSpotifySavedTracksJob.perform_later(user.id)

      user
    rescue StandardError => e
      Rails.logger.error("Error in User.from_omniauth: #{e.message}")
      raise e unless user.persisted?
      user
    end
  end
  def spotify_hash
    JSON.parse(self[:spotify_hash]) rescue {}
  end

  def spotify_hash=(value)
    self[:spotify_hash] = value.is_a?(String) ? value : value.to_json
  end
  after_create :fetch_spotify_tracks

  private

  def fetch_spotify_tracks
    return unless provider == 'spotify'
    FetchSpotifySavedTracksJob.perform_later(id)
  end

  def create_profile
      build_profile.save
  end
end
