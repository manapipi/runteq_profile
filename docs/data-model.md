# データベースの設計

1人の User（ログイン情報）が、1つの Profile（プロフ帳）を持つ。

## users（ログインに使う情報。ほかの人には見せない）

| カラム | 型 | 内容 |
|---|---|---|
| email | string | メールアドレス。必須、重複なし |
| password_digest | string | 暗号化したパスワード。必須 |

合言葉はデータベースに入れず、環境変数で持つ。

## profiles（プロフ帳に載せる情報）

| カラム | 型 | 内容 |
|---|---|---|
| user_id | bigint | だれのプロフか。必須、重複なし |
| nickname | string | ニックネーム。必須 |
| call_name | string | 「〇〇って呼んでね！」の〇〇 |
| color | string | プロフの色（pink、blue、yellow、green、orange、purple）。選んでいないときは空 |
| term | integer | 期（72期なら 72）。運営の人だけは空でもよい |
| staff | boolean | 運営メンバーか。必須 |
| visibility | integer | 公開範囲。0: 非公開、1: 同じ期だけ、2: 全員に公開。必須 |
| birth_month / birth_day | integer | 誕生日。生まれた年は持たない |
| personality / charm_point | string | 性格、チャームポイント |
| mbti | string | MBTI の16タイプ（INFP など）。選んでいないときは空 |
| hobby / day_off | string | 趣味、休日にしていること |
| favorite_food / recommended_snack / disliked_food | string | 好きな食べ物、おすすめのお菓子、苦手な食べ物 |
| current_obsession / favorite_music | string | 最近ハマっていること、推し・好きな音楽 |
| joined_reason | text | RUNTEQ に入ったきっかけ |
| learning | string | いま勉強中のこと |
| portfolio_url | string | ソーシャルポートフォリオの URL |
| night_person / shy / indoor | boolean | ○×：夜型、人見知り、インドア派 |
| likes_takenoko / likes_cats / plans_trips | boolean | ○×：たけのこ派、猫派、旅行は計画派 |
| secret | text | 実はわたし… |
| million_yen / magic / desert_island | text | 100万円、魔法、無人島 |
| favorite_topic / message | text | ふられると喜ぶ話題、みんなへひとこと |

- photo_updated_at（datetime）：写真を最後に変えた日時。写真がないときは空
- 星座は誕生日から計算するので、保存しない
- ○×は、○ = true、× = false、答えていない = 空（nil）

## profile_photos（写真の中身）

| カラム | 型 | 内容 |
|---|---|---|
| profile_id | bigint | どのプロフの写真か。必須、重複なし |
| data | binary | 480×480 の WebP に縮めた写真。必須 |

公開先のサーバーに保存したファイルは消えてしまうので、写真もデータベースに入れる。

## 見られる人のルール

次のどれかに当てはまるプロフだけを、一覧と詳細に出す。

1. 自分のプロフ
2. 「全員に公開」のプロフ
3. 「同じ期だけ」で、自分と期が同じプロフ（期がない人は、この設定を選べない）

URL を直接打っても、見られないプロフは開けないようにする。
