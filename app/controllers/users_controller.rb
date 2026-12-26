class UsersController < ApplicationController
  skip_before_action :require_login
  before_action :redirect_if_logged_in

  # 合言葉を何度も試されないように、回数を制限する
  rate_limit to: 30, within: 3.minutes, only: :create,
             with: -> { redirect_to signup_path, alert: t("flash.too_many_requests") }

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)

    if !valid_passcode?
      @user.errors.add(:base, t(".wrong_passcode"))
      render :new, status: :unprocessable_content
    elsif @user.save
      log_in(@user)
      redirect_to new_my_profile_path, notice: t(".success")
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def user_params
    params.expect(user: [ :email, :password, :password_confirmation ])
  end

  # 合言葉が設定されていないときは、だれも登録できないようにする
  def valid_passcode?
    expected = ENV["SIGNUP_PASSCODE"].to_s
    expected.present? && ActiveSupport::SecurityUtils.secure_compare(params[:passcode].to_s.strip, expected)
  end
end
