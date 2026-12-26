class ProfilesController < ApplicationController
  before_action :set_profile

  def show; end

  # 写真も、プロフを見てもよい人だけに渡す。撮った場所などの情報は消す
  def photo
    return head(:not_found) unless @profile.photo.attached?

    image = @profile.photo.variant(resize_to_fill: [ 480, 480 ], format: :webp, saver: { strip: true }).processed.image
    send_data image.download, type: "image/webp", disposition: "inline"
  end

  private

  # 見られないプロフは「見つからない」にする（あることも知らせない）
  def set_profile
    @profile = Profile.visible_to(current_user).find(params[:id])
  end
end
