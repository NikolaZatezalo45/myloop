Rails.application.routes.draw do
  # restoreable for paranoid
  concern :restorable do
    member do
      patch :restore
    end
  end

  # Devise routes for authentication
  devise_for :users, controllers: {
    registrations: "users/registrations",
    sessions: "users/sessions",
    passwords: "users/passwords"
  }

  # Authenticated root paths
  authenticated :user do
    root to: redirect { |params, request|
      user = request.env["warden"].user
      if user.admin?
        "/admin/businesses/#{user.business_id}/dashboard"
      elsif user.client?
        "/client/dashboard"
      elsif user.employee?
        "/employee/dashboard"
      else
        "/"
      end
    }, as: :authenticated_root
  end

  # Unauthenticated root path
  unauthenticated do
    root "home#index"
  end

  # about page
  get "about", to: "home#about", as: :about

  # Business routes for admins
  resources :businesses, only: [ :new, :create ]

  # Admin namespace
  namespace :admin do
    resources :logs
    resources :businesses, only: [ :show ] do
      get "dashboard", to: "dashboard#index", as: :dashboard
      resources :assignments, only: [ :index, :create, :destroy ]
      resources :clients, concerns: :restorable
      resources :employees, concerns: :restorable
      resources :admins, concerns: :restorable
    end
  end

  # Employee namespace
  namespace :employee do
    get "dashboard", to: "dashboard#index"
  end

  # Client namespace
  namespace :client do
    get "dashboard", to: "dashboard#index"
  end

  # Logs for employees
  resources :logs, only: [ :index, :create, :update ]

  # confirmation on logs
  post "/twilio/webhook", to: "twilio#webhook"
end
