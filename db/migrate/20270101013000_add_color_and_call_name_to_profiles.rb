class AddColorAndCallNameToProfiles < ActiveRecord::Migration[8.1]
  def change
    # プロフの色。選んでいないときは空
    add_column :profiles, :color, :string
    # 「〇〇って呼んでね！」の〇〇
    add_column :profiles, :call_name, :string
  end
end
