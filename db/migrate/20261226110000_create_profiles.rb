class CreateProfiles < ActiveRecord::Migration[8.1]
  def change
    create_table :profiles do |t|
      # 1人に1冊だけなので、user_id の重複を許さない
      t.references :user, null: false, foreign_key: true, index: { unique: true }

      t.string :nickname, null: false
      t.integer :term, null: false
      # 0: 非公開、1: 同じ期だけ、2: 全員に公開
      t.integer :visibility, null: false, default: 0

      t.integer :birth_month
      t.integer :birth_day
      t.string :hobby
      t.string :day_off

      t.string :reason
      t.string :learning
      t.string :study_time
      t.text :achievement
      t.text :recent_error
      t.string :github_url
      t.string :x_url

      # ○×コーナー。答えていないときは空のまま
      t.boolean :night_person
      t.boolean :shy
      t.boolean :likes_errors
      t.boolean :likes_backend
      t.boolean :indoor
      t.boolean :afraid_of_terminal

      t.text :dream_app
      t.text :million_yen
      t.text :after_graduation
      t.text :message

      t.timestamps
    end

    add_index :profiles, :term
  end
end
