Rails.application.routes.draw do
  get "up" => "rails/health#show",
      as: :rails_health_check

  root "items#index"

  get "/login", to: "sessions#new", as: :login
  post "/login", to: "sessions#create"

  delete "/logout",
         to: "sessions#destroy",
         as: :logout

  resources :items, only: [:index, :show] do
    resources :claims, only: [:new, :create]
  end

  resources :claims, only: [:index, :show]
end