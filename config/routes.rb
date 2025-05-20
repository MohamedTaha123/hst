Rails.application.routes.draw do
  root "home#index"
  devise_for :users

  resources :games, only: [:new, :create, :show] do
    resources :questions, only: [] do
      member do
        post :answer
      end
    end
  end

  # Health check endpoint
  get "up" => "rails/health#show", as: :rails_health_check
end
