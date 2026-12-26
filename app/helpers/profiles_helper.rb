module ProfilesHelper
  # 答えを、プロフ帳らしいマーカー付きの文字にする
  def marker(text, color)
    tag.span(text, class: "marker marker-#{color}")
  end
end
