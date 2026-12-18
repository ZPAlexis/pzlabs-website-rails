Rails.application.routes.draw do
  namespace :api do
    post "record-event", to: "events#create"
    get  "metrics/coins", to: "events#metrics"
  end

  scope "(:locale)", locale: /en|pt/ do
    get "about", to: "pages#about", as: :about
    get "projects", to: "pages#projects", as: :projects
    get "dev", to: "pages#dev", as: :dev
    get "play", to: "pages#play", as: :play

    get "projects/games", to: "pages#games", as: :games
    get "projects/born_survivor", to: "pages#born_survivor", as: :pages_born_survivor
    get "projects/flappy_astronaut", to: "pages#flappy_astronaut", as: :pages_flappy_astronaut
    get "projects/trofy", to: "pages#trofy", as: :pages_trofy
    get "projects/acoelho", to: "pages#acoelho", as: :pages_acoelho
    get "projects/n8n_whatsapp", to: "pages#n8n_whatsapp", as: :pages_n8n_whatsapp
    get "projects/jiko", to: "pages#jiko", as: :pages_jiko
    get "projects/provenance_pipeline", to: "pages#provenance_pipeline", as: :pages_provenance_pipeline

    root "pages#index"
  end

  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  get "up" => "rails/health#show", as: :rails_health_check
  get "/.well-known/appspecific/com.chrome.devtools.json", to: proc { [ 200, {}, [ "{}" ] ] }
end
