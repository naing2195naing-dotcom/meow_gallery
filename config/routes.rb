Rails.application.routes.draw do
  namespace :admin do
    root "dashboards#index"

    get "login", to: "sessions#new"
    post "login", to: "sessions#create"
    delete "logout", to: "sessions#destroy"

    resources :users, only: %i[index show destroy]
  end

  resources :users, only: %i[show edit update destroy] do
    resource :relationship, only: %i[create destroy]

    member do
      get :following
      get :followers
    end
  end

  resources :posts do
    resources :comments, only: %i[create destroy]
    resource :like, only: %i[create destroy]
  end

  get "search", to: "searches#index", as: :search
  get "favorites", to: "favorites#index", as: :favorites

  get "/signup", to: "registrations#new", as: :signup
  post "/signup", to: "registrations#create"

  get "/login", to: "sessions#new", as: :new_session
  post "/login", to: "sessions#create", as: :session
  delete "/logout", to: "sessions#destroy", as: :logout

  post "/guest_login", to: "sessions#guest_login", as: :guest_login

  resources :passwords, param: :token

  root "homes#top"
  get "about", to: "homes#about"

  get "up" => "rails/health#show", as: :rails_health_check
end
