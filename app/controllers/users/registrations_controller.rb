# frozen_string_literal: true

class Users::RegistrationsController < Devise::RegistrationsController
  before_action :configure_permitted_parameters

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:account_update, except: [:password, :email])
  end

  def update_resource(resource, params)
    resource.update_without_password(params)
  end
end
