Rails.application.routes.draw do
  # No self sign-up: users are managed by admins through Administrate (/admin).
  devise_for :users, skip: :registrations

  resources :log_mails, only: %i[index show destroy] do
    get :summary, on: :member
    post :fetch, on: :collection
    get :fetch_status, on: :collection
  end

  namespace :admin do
    resources :users
    root to: "users#index"
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  root "welcome#index"
end
