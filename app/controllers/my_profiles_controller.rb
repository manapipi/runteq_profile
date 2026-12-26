class MyProfilesController < ApplicationController
  before_action :redirect_if_written, only: %i[ new create ]
  before_action :set_profile, only: %i[ show edit update ]

  def show
    redirect_to profile_path(@profile)
  end

  def new
    @profile = Profile.new(visibility: :everyone)
  end

  def create
    @profile = Profile.new(profile_params)
    @profile.user = current_user

    if @profile.save
      redirect_to profile_path(@profile), notice: t(".success")
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit; end

  def update
    if @profile.update(profile_params)
      @profile.photo.purge if params[:remove_photo] == "1" && profile_params[:photo].blank?
      redirect_to profile_path(@profile), notice: t(".success")
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  # 自分のプロフだけを取り出す（ほかの人のプロフは直せない）
  def set_profile
    @profile = current_user.profile
    redirect_to new_my_profile_path unless @profile
  end

  def redirect_if_written
    redirect_to profile_path(current_user.profile) if current_user.profile
  end

  def profile_params
    params.expect(profile: [
      :nickname, :term, :staff, :visibility, :birth_month, :birth_day, :photo, :portfolio_url,
      *Profile::SHORT_ANSWERS, *Profile::LONG_ANSWERS, *Profile::QUIZZES
    ])
  end
end
