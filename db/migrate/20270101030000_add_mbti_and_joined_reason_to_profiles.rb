class AddMbtiAndJoinedReasonToProfiles < ActiveRecord::Migration[8.1]
  def change
    # MBTI の 16 タイプ。選んでいないときは空
    add_column :profiles, :mbti, :string
    # RUNTEQ に入ったきっかけ
    add_column :profiles, :joined_reason, :text
  end
end
