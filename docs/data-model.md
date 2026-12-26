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
| term | integer | 期（72期なら 72）。必須 |
| visibility | integer | 公開範囲。0: 非公開、1: 同じ期だけ、2: 全員に公開。必須 |
| birth_month / birth_day | integer | 誕生日。生まれた年は持たない |
| hobby | string | 趣味 |
| day_off | string | 休日にしていること |
| reason | string | 始めたきっかけ |
| learning | string | いま勉強中のこと |
| study_time | string | よく勉強する時間 |
| achievement | text | 最近できるようになったこと |
| recent_error | text | 最近ハマったエラー |
| dream_app | text | もし、どんなアプリでも作れたら |
| million_yen | text | もし100万円当たったら |
| after_graduation | text | 卒業したらやりたいこと |
| message | text | みんなへひとこと |
| github_url / x_url | string | リンク |
| night_person | boolean | 朝より夜のほうが集中できる |
| shy | boolean | 実は人見知り |
| likes_errors | boolean | エラーが出ると燃える |
| likes_backend | boolean | 見た目より裏側を作るのが好き |
| indoor | boolean | アウトドアよりインドア |
| afraid_of_terminal | boolean | 黒い画面がまだこわい |

- 写真は Active Storage（Rails の画像保存機能）を使うので、カラムは作らない
- 星座は誕生日から計算するので、保存しない
- ○×は、○ = true、× = false、答えていない = 空（nil）

## 見られる人のルール

次のどれかに当てはまるプロフだけを、一覧と詳細に出す。

1. 自分のプロフ
2. 「全員に公開」のプロフ
3. 「同じ期だけ」で、自分と期が同じプロフ

URL を直接打っても、見られないプロフは開けないようにする。
