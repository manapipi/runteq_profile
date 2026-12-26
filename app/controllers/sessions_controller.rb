class SessionsController < ApplicationController
  skip_before_action :require_login, only: %i[ new create ]
  before_action :redirect_if_logged_in, only: %i[ new create ]

  # パスワードを何度も試されないように、回数を制限する
  rate_limit to: 10, within: 3.minutes, only: :create,
             with: -> { redirect_to login_path, alert: t("flash.too_many_requests") }

  def new; end

  def create
    user = User.authenticate_by(email: params[:email].to_s, password: params[:password].to_s)

    if user
      log_in(user)
      redirect_to root_path, notice: t(".success")
    else
      # メールとパスワードのどちらが違うかは教えない（登録の有無を知られないように）
      flash.now[:alert] = t(".failure")
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    reset_session
    redirect_to login_path, notice: t(".success"), status: :see_other
  end
end
