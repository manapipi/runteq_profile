class User < ApplicationRecord
  # パスワードを暗号化して保存し、ログインのときに照らし合わせられるようにする
  has_secure_password

  # 1人が1冊のプロフ帳を持つ。ユーザーを消したら、プロフ帳も消える
  has_one :profile, dependent: :destroy

  # 前後の空白を取り、小文字にそろえる（大文字と小文字のちがいで別人にならないように）
  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP, allow_blank: true }
  validates :password, length: { minimum: 8 }, allow_blank: true
end
