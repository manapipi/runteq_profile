# 見た目を確かめるための、架空の人のプロフ。開発用だけに入れる
if Rails.env.development?
  samples = [
    { nickname: "ラムネ", term: 72, hobby: "銭湯", favorite_food: "プリン", learning: "JavaScript", message: "朝活いっしょにやろう" },
    { nickname: "もなか", term: 73, hobby: "編み物", favorite_food: "たい焼き", learning: "Rails応用", message: "もくもく会によくいます" },
    { nickname: "カワウソ", term: 70, hobby: "水族館", favorite_food: "サーモン", learning: "卒業制作", message: "卒業制作がんばり中" },
    { nickname: "ゆずこ", term: 72, hobby: "ボードゲーム", favorite_food: "カレー", learning: "Ruby入門", message: "名前だけでも覚えてって", visibility: :same_term },
    { nickname: "テトラ", term: 71, hobby: "自作キーボード", favorite_food: "ピザ", learning: "Docker", message: "黒い画面にも慣れてきた" },
    { nickname: "ぽんず", term: 73, hobby: "料理", favorite_food: "水炊き", learning: "Rails基礎", message: "鍋の季節がやってきた" },
    { nickname: "みかづき", term: 74, hobby: "天体観測", favorite_food: "ラーメン", learning: "Git", message: "夜型です。夜に話そう" },
    { nickname: "ひみつ", term: 72, hobby: "かくれんぼ", favorite_food: "コロッケ", learning: "SQL", message: "非公開なので見えません", visibility: :hidden },
    { nickname: "うんえいさん", staff: true, hobby: "キャンプ", favorite_food: "おにぎり", message: "気軽に声をかけてね" }
  ]

  samples.each.with_index(1) do |attributes, number|
    user = User.find_or_create_by!(email: "sample#{number}@example.com") do |new_user|
      new_user.password = SecureRandom.hex(16)
    end
    Profile.find_or_create_by!(user: user) { |profile| profile.assign_attributes({ visibility: :everyone }.merge(attributes)) }
  end
end
