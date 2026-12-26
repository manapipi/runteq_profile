class HomeController < ApplicationController
  def index
    @my_profile = current_user.profile
    @term = params[:term].to_s[/\A\d{1,3}\z/]
    @staff_only = params[:term] == "staff"
    @word = params[:word].to_s

    # 自分が見てもよいプロフだけを、もとにする
    visible_profiles = Profile.visible_to(current_user)
    @terms = visible_profiles.where.not(term: nil).distinct.order(term: :desc).pluck(:term)

    @profiles = visible_profiles.search(@word).with_attached_photo.order(Profile.arel_table[:term].desc.nulls_last, id: :desc)
    @profiles = @profiles.where(term: @term) if @term
    @profiles = @profiles.where(staff: true) if @staff_only
  end
end
