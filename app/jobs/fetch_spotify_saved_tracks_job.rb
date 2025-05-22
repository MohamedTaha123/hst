class FetchSpotifySavedTracksJob < ApplicationJob
  queue_as :default

  def perform(user_id)
    user = User.find(user_id)
    return unless user.provider == 'spotify'

    service = SpotifySavedTracksService.new(user)
    tracks = service.fetch_saved_tracks

    # Here you can process the tracks as needed
    # For example, save them to the database
    Rails.logger.info("Fetched #{tracks.count} saved tracks for user #{user.id}")
  end
 end