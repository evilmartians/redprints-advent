Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up", to: "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  namespace :auth do
    get "sign_in", to: "sessions#new"
    delete "sign_out", to: "sessions#destroy"

    resources :magic_links, only: [:create, :show]
    resources :registrations, only: [:new, :create]

    get "failure", to: "omniauth#failure"
    scope ":provider/callback", constraints: ->(req) { req.env.dig("omniauth.params", "intent") == "connect" } do
      match "/", to: "/profiles/oauth_providers#create", via: [:get, :post]
    end
    get ":provider/callback", to: "omniauth#create", as: :oauth_callback
    post ":provider/callback", to: "omniauth#create"
    # Served by the OmniAuth middleware; declared to have a named route
    post ":provider", to: ->(_env) { [404, {}, ["Not Found"]] }, as: :oauth
  end

  get "about", to: "about#index"

  resource :feed, only: [:show]

  resource :profile, only: [:edit, :update] do
    resources :oauth_providers, only: [:destroy], module: :profiles
    resource :notification_settings, only: [:update], module: :profiles
  end

  draw :dev

  get "/_pretend_" => "admin#impersonate", :as => :impersonate

  # Admin panel (see config/initializers/avo.rb)
  mount_avo

  resources :questions, only: [:show] do
    resources :replies, only: [:create, :update, :destroy], shallow: true do
      resources :reactions, only: [:create], defaults: {reactable: "reply"}
      resource :translation, only: [:create], defaults: {localizable: "reply"}
      resource :subscription, only: [:create, :destroy], module: :replies

      resources :comments, only: [:index, :create, :update, :destroy] do
        resources :reactions, only: [:create], defaults: {reactable: "comment"}
        resource :translation, only: [:create], defaults: {localizable: "comment"}
      end
    end
  end

  resources :reactions, only: [:destroy]

  get "people/mentions", to: "people/mentions#index", as: :people_mentions

  scope "people/@:nickname", constraints: {nickname: /[a-z0-9_-]+/} do
    get "/", to: "people#show", as: :person
    resource :follow, only: [:create, :destroy], module: :people, as: :person_follow
  end

  resources :notifications, only: [:index, :show, :destroy] do
    collection do
      delete "/" => "notifications#destroy_all"
    end
  end

  # Defines the root path route ("/")
  root "questions#index"
end
