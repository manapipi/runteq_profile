Rails.application.routes.draw do
  root "home#index"

  # ユーザー登録
  get "signup", to: "users#new"
  post "signup", to: "users#create"

  # ログイン・ログアウト
  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"

  # 自分のプロフ（書く・直す・公開範囲を変える）
  resource :my_profile, only: %i[ show new create edit update ] do
    resource :visibility, only: :update, controller: "visibilities"
  end

  # みんなのプロフ（見るだけ）
  resources :profiles, only: :show do
    get :photo, on: :member
  end

  # アプリが動いているかを確かめる URL（公開先のサービスが使う）
  get "up" => "rails/health#show", as: :rails_health_check
end
