# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2027_01_01_030000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "profile_photos", force: :cascade do |t|
    t.bigint "profile_id", null: false
    t.binary "data", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["profile_id"], name: "index_profile_photos_on_profile_id", unique: true
  end

  create_table "profiles", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "nickname", null: false
    t.integer "term"
    t.integer "visibility", default: 0, null: false
    t.integer "birth_month"
    t.integer "birth_day"
    t.string "hobby"
    t.string "day_off"
    t.string "learning"
    t.boolean "night_person"
    t.boolean "shy"
    t.boolean "indoor"
    t.text "million_yen"
    t.text "message"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "staff", default: false, null: false
    t.string "portfolio_url"
    t.string "personality"
    t.string "charm_point"
    t.string "favorite_food"
    t.string "recommended_snack"
    t.string "disliked_food"
    t.string "current_obsession"
    t.string "favorite_music"
    t.text "secret"
    t.text "magic"
    t.text "desert_island"
    t.text "favorite_topic"
    t.boolean "likes_takenoko"
    t.boolean "likes_cats"
    t.boolean "plans_trips"
    t.datetime "photo_updated_at"
    t.string "color"
    t.string "call_name"
    t.string "mbti"
    t.text "joined_reason"
    t.index ["term"], name: "index_profiles_on_term"
    t.index ["user_id"], name: "index_profiles_on_user_id", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "profile_photos", "profiles"
  add_foreign_key "profiles", "users"
end
