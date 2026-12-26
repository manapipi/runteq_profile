class Profile < ApplicationRecord
  QUIZZES = %i[ night_person shy likes_errors likes_backend indoor afraid_of_terminal ].freeze
  SHORT_ANSWERS = %i[ hobby day_off reason learning study_time ].freeze
  LONG_ANSWERS = %i[ achievement recent_error dream_app million_yen after_graduation message ].freeze
  PHOTO_TYPES = %w[ image/png image/jpeg image/webp ].freeze

  # [ その星座の最後の日（月×100＋日）, 星座 ]
  ZODIAC_SIGNS = [
    [ 119, "やぎ座" ], [ 218, "みずがめ座" ], [ 320, "うお座" ], [ 419, "おひつじ座" ],
    [ 520, "おうし座" ], [ 621, "ふたご座" ], [ 722, "かに座" ], [ 822, "しし座" ],
    [ 922, "おとめ座" ], [ 1023, "てんびん座" ], [ 1122, "さそり座" ], [ 1221, "いて座" ],
    [ 1231, "やぎ座" ]
  ].freeze

  belongs_to :user
  has_one_attached :photo

  enum :visibility, { hidden: 0, same_term: 1, everyone: 2 }, prefix: true, validate: true

  normalizes :nickname, :github_url, :x_url, with: ->(value) { value.strip }

  validates :user_id, uniqueness: true
  validates :nickname, presence: true, length: { maximum: 20 }
  validates :term, presence: true, numericality: { only_integer: true, in: 1..999, allow_blank: true }
  validates(*SHORT_ANSWERS, length: { maximum: 50 })
  validates(*LONG_ANSWERS, length: { maximum: 200 })
  # 決まったサイトの URL だけを受け付ける（あやしいリンクを入れられないように）
  validates :github_url, format: { with: %r{\Ahttps://github\.com/\S+\z}, message: :github_url }, allow_blank: true
  validates :x_url, format: { with: %r{\Ahttps://(x|twitter)\.com/\S+\z}, message: :x_url }, allow_blank: true
  validate :birthday_must_exist
  validate :photo_must_be_small_image

  # user が見てもよいプロフだけを取り出す。一覧も詳細も、必ずここを通す
  def self.visible_to(user)
    profiles = visibility_everyone.or(where(user_id: user.id))
    term = where(user_id: user.id).pick(:term)
    term ? profiles.or(visibility_same_term.where(term: term)) : profiles
  end

  def owned_by?(user)
    user_id == user.id
  end

  def birthday?
    birth_month.present? && birth_day.present?
  end

  def zodiac_sign
    return unless birthday?

    number = birth_month * 100 + birth_day
    ZODIAC_SIGNS.find { |last_day, _| number <= last_day }&.last
  end

  def answered_quizzes
    QUIZZES.reject { |quiz| self[quiz].nil? }
  end

  private

  def birthday_must_exist
    return if birth_month.blank? && birth_day.blank?

    # 2月29日も選べるように、うるう年の 2000 年で確かめる
    valid = birthday? && Date.valid_date?(2000, birth_month, birth_day)
    errors.add(:base, :invalid_birthday) unless valid
  end

  def photo_must_be_small_image
    return unless photo.attached?

    errors.add(:photo, :invalid_type) unless photo.content_type.in?(PHOTO_TYPES)
    errors.add(:photo, :too_big) if photo.byte_size > 5.megabytes
  end
end
