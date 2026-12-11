Rails.application.routes.draw do
  get "up" => "rails/health#show",
      as: :rails_health_check

  root "items#index"

  get "/dashboard", to: "dashboard#index", as: :dashboard

  get "/login", to: "sessions#new", as: :login
  post "/login", to: "sessions#create"

  delete "/logout",
         to: "sessions#destroy",
         as: :logout

  get "/register", to: "users#new", as: :register
  post "/register", to: "users#create"

  resources :items, only: [ :index, :show ] do
    resources :claims, only: [ :new, :create ]
  end

  resources :claims, only: [ :index, :show ]

  namespace :staff do
    root "dashboard#index"
    resources :items, only: [ :index, :show, :new, :create, :edit, :update, :destroy ]
    resources :claims, only: [ :index, :show, :update ]
    resources :collections, only: [ :create ]
  end

  namespace :admin do
    root "dashboard#index"
    resources :users, only: [ :index, :new, :create, :edit, :update, :destroy ]
    resources :facilities, only: [ :index, :new, :create, :edit, :update, :destroy ]
    resources :audit_logs, only: [ :index ]
    post "/users", to: "users#create", as: :admin_users
  end

  namespace :claimant do
    root "dashboard#index"
  end
end
