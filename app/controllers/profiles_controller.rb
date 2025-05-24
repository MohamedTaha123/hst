class ProfilesController < ApplicationController
    before_action :authenticate_user!
    before_action :set_profile, only: [:edit, :update]

    def edit
      @profile = current_user.profile || current_user.build_profile
    end

    def update
      @profile = current_user.profile || current_user.build_profile
      if @profile.update(profile_params)
        redirect_to edit_user_registration_path, notice: 'Profile updated successfully'
      else
        render :edit
      end
    end


    private

    def set_profile
      @profile = current_user.profile || current_user.build_profile
    end

    def profile_params
      params.require(:profile).permit(:short_description, :soundcloud_link, :deezer_link)
    end
  end
