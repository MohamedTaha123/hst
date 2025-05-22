class HomeController < ApplicationController
  def index
    if user_signed_in?
      @user_tracks = current_user.user_tracks.order(created_at: :desc)

      # Optionally refresh tracks if needed
      if @user_tracks.empty? || should_refresh_tracks?
        FetchSpotifySavedTracksJob.perform_later(current_user.id)
      end
    end
  end

  def show_tracks
    @user_tracks = current_user.user_tracks.order(created_at: :desc)

  end

  private

  def should_refresh_tracks?
    # Refresh if last track was added more than 1 day ago
    last_refresh = current_user.user_tracks.maximum(:created_at)
    last_refresh.nil? || last_refresh < 1.day.ago
  end


end
