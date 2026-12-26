Rails.application.routes.draw do
  root "home#index"

  # ユーザー登録
  get "signup", to: "users#new"
  post "signup", to: "users#create"

  # ログイン・ログアウト
  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"

  # アプリが動いているかを確かめる URL（公開先のサービスが使う）
  get "up" => "rails/health#show", as: :rails_health_check
end
