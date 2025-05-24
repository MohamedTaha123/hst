Rails.application.routes.draw do
  mount_avo

  root "home#index"
  devise_for :users, controllers: {
    registrations: 'users/registrations',
    omniauth_callbacks: 'users/omniauth_callbacks'
  }
  resources :users do
    resource :profile, only: [:edit, :update]
  end
  resources :games, only: [:new, :create, :show] do
    resources :questions, only: [] do
      member do
        post :answer
      end

    end
    collection do
      get :stats, as: 'game_stats'
    end
    member do
      get 'game_stats'
    end
  end
  # Health check endpoint
  get "up" => "rails/health#show", as: :rails_health_check
  get 'show_tracks', to: 'home#show_tracks'
end


