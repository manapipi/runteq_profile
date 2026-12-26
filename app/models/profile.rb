class Profile < ApplicationRecord
  QUIZZES = %i[ night_person shy indoor likes_takenoko likes_cats plans_trips ].freeze
  SHORT_ANSWERS = %i[
    personality charm_point hobby day_off favorite_food recommended_snack disliked_food
    current_obsession favorite_music learning
  ].freeze
  LONG_ANSWERS = %i[ secret million_yen magic desert_island favorite_topic message ].freeze
  SEARCH_COLUMNS = %w[ nickname hobby favorite_food current_obsession favorite_music learning message ].freeze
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

  normalizes :nickname, :portfolio_url, with: ->(value) { value.strip }

  validates :user_id, uniqueness: true
  validates :nickname, presence: true, length: { maximum: 20 }
  # 期は必須。ただし、運営の人はなくてもよい
  validates :term, presence: true, unless: :staff?
  validates :term, numericality: { only_integer: true, in: 1..999 }, allow_blank: true
  validates(*SHORT_ANSWERS, length: { maximum: 50 })
  validates(*LONG_ANSWERS, length: { maximum: 200 })
  # https:// から始まる URL だけを受け付ける（あやしいリンクを入れられないように）
  validates :portfolio_url, format: { with: %r{\Ahttps://\S+\z}, message: :portfolio_url }, allow_blank: true
  validate :term_needed_for_same_term
  validate :birthday_must_exist
  validate :photo_must_be_small_image

  # user が見てもよいプロフだけを取り出す。一覧も詳細も、必ずここを通す
  def self.visible_to(user)
    profiles = visibility_everyone.or(where(user_id: user.id))
    term = where(user_id: user.id).pick(:term)
    term ? profiles.or(visibility_same_term.where(term: term)) : profiles
  end

  # SEARCH_COLUMNS のどれかに、言葉が入っているプロフを探す
  def self.search(word)
    return all if word.blank?

    pattern = "%#{sanitize_sql_like(word.strip)}%"
    where(SEARCH_COLUMNS.map { |column| "#{column} ILIKE :pattern" }.join(" OR "), pattern: pattern)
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

  def term_needed_for_same_term
    errors.add(:base, :same_term_without_term) if visibility_same_term? && term.blank?
  end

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
