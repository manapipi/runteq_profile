class ApplicationController < ActionController::Base
  # 新しめのブラウザだけを受け付ける
  allow_browser versions: :modern

  # JavaScript の設定が変わったら、古い画面を使い回さない
  stale_when_importmap_changes

  # どの画面も、まずログインを確かめる
  before_action :require_login

  helper_method :current_user, :logged_in?

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def logged_in?
    current_user.present?
  end

  def require_login
    redirect_to login_path, alert: t("flash.require_login") unless logged_in?
  end

  def redirect_if_logged_in
    redirect_to root_path if logged_in?
  end

  def log_in(user)
    # ログインの前後でセッションを作り直し、なりすましを防ぐ
    reset_session
    session[:user_id] = user.id
  end
end
