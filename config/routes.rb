Rails.application.routes.draw do
  root "homes#top"
  get "users/account"
  devise_for :users, controllers: {
    registrations: "users/registrations"
  }

  get "users/account", to: "users#account"
  get "users/profile", to: "users#profile"
  get "users/profile/edit", to: "users#edit_profile", as: :edit_users_profile
  patch "users/profile", to: "users#update_profile"

    resources :rooms, only: [ :index, :new, :create, :show, :edit, :update, :destroy ] do
    collection do
      get :search
    end
    resources :reservations, only: [ :new, :create, :edit, :update, :show, :destroy ] do
      collection do
        post :confirm
      end
    end
  end
  resources :reservations, only: [ :index ]


  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  # Defines the root path route ("/")
  # root "posts#index"
end
