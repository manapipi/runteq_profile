module ProfilesHelper
  CARD_COLORS = %w[ pink blue yellow green orange purple ].freeze

  # プロフごとに、いつも同じ色のカードになるようにする
  def card_color(profile)
    CARD_COLORS[profile.id % CARD_COLORS.size]
  end

  # 「72期」「運営」「72期・運営」のように、その人の所属を表す
  def belonging(profile)
    [ (t("belonging.term", term: profile.term) if profile.term), (t("belonging.staff") if profile.staff?) ].compact.join("・")
  end

  # https:// から始まる URL だけを返す（あやしいリンクを画面に出さないための、2つ目の確認）
  def https_url(url)
    url if url.to_s.start_with?("https://")
  end

  # 答えを、プロフ帳らしいマーカー付きの文字にする
  def marker(text, color)
    tag.span(text, class: "marker marker-#{color}")
  end
end
