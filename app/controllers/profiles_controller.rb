class ProfilesController < ApplicationController
  before_action :set_profile

  def show; end

  # 写真も、プロフを見てもよい人だけに渡す
  def photo
    photo = @profile.stored_photo
    return head(:not_found) unless photo

    send_data photo.data, type: "image/webp", disposition: "inline"
  end

  private

  # 見られないプロフは「見つからない」にする（あることも知らせない）
  def set_profile
    @profile = Profile.visible_to(current_user).find(params[:id])
  end
end
