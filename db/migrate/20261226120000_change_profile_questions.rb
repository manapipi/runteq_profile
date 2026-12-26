class ChangeProfileQuestions < ActiveRecord::Migration[8.1]
  def change
    # 運営の人は、期がなくてもよい
    add_column :profiles, :staff, :boolean, null: false, default: false
    change_column_null :profiles, :term, true

    # プログラミングの質問を減らす
    remove_column :profiles, :reason, :string
    remove_column :profiles, :study_time, :string
    remove_column :profiles, :achievement, :text
    remove_column :profiles, :recent_error, :text
    remove_column :profiles, :dream_app, :text
    remove_column :profiles, :after_graduation, :text
    remove_column :profiles, :likes_errors, :boolean
    remove_column :profiles, :likes_backend, :boolean
    remove_column :profiles, :afraid_of_terminal, :boolean

    # リンクは、ソーシャルポートフォリオの 1 つだけにする
    remove_column :profiles, :github_url, :string
    remove_column :profiles, :x_url, :string
    add_column :profiles, :portfolio_url, :string

    # その人らしさがわかる質問を足す
    add_column :profiles, :personality, :string
    add_column :profiles, :charm_point, :string
    add_column :profiles, :favorite_food, :string
    add_column :profiles, :recommended_snack, :string
    add_column :profiles, :disliked_food, :string
    add_column :profiles, :current_obsession, :string
    add_column :profiles, :favorite_music, :string
    add_column :profiles, :secret, :text
    add_column :profiles, :magic, :text
    add_column :profiles, :desert_island, :text
    add_column :profiles, :favorite_topic, :text
    add_column :profiles, :likes_takenoko, :boolean
    add_column :profiles, :likes_cats, :boolean
    add_column :profiles, :plans_trips, :boolean
  end
end
