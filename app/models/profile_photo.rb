require "vips"

# プロフの写真。小さく縮めて、データベースに入れる
class ProfilePhoto < ApplicationRecord
  SIZE = 480
  MAX_PIXELS = 50_000_000

  belongs_to :profile

  validates :data, presence: true

  # 写真を 480×480 の WebP に縮める。撮った場所などの情報も消える。画像でなければ nil を返す
  def self.shrink(path)
    image = Vips::Image.new_from_file(path)
    return if image.width * image.height > MAX_PIXELS

    Vips::Image.thumbnail(path, SIZE, height: SIZE, crop: :centre).webpsave_buffer(strip: true, Q: 80)
  rescue Vips::Error
    nil
  end
end
