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

ActiveRecord::Schema[8.0].define(version: 2025_05_24_195900) do
  create_table "active_admin_comments", force: :cascade do |t|
    t.string "namespace"
    t.text "body"
    t.string "resource_type"
    t.integer "resource_id"
    t.string "author_type"
    t.integer "author_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["author_type", "author_id"], name: "index_active_admin_comments_on_author"
    t.index ["namespace"], name: "index_active_admin_comments_on_namespace"
    t.index ["resource_type", "resource_id"], name: "index_active_admin_comments_on_resource"
  end

  create_table "admin_users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_admin_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_admin_users_on_reset_password_token", unique: true
  end

  create_table "answers", force: :cascade do |t|
    t.integer "question_id", null: false
    t.integer "game_player_id", null: false
    t.integer "selected_index"
    t.boolean "correct"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.boolean "timeout"
    t.index ["game_player_id"], name: "index_answers_on_game_player_id"
    t.index ["question_id"], name: "index_answers_on_question_id"
    t.index ["user_id"], name: "index_answers_on_user_id"
  end

  create_table "game_players", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "game_id", null: false
    t.integer "score", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["game_id"], name: "index_game_players_on_game_id"
    t.index ["user_id"], name: "index_game_players_on_user_id"
  end

  create_table "games", force: :cascade do |t|
    t.integer "mode", default: 0
    t.integer "status", default: 0
    t.integer "current_question"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.datetime "timeout_started_at"
  end

  create_table "profiles", force: :cascade do |t|
    t.integer "user_id", null: false
    t.text "short_description"
    t.string "soundcloud_link"
    t.string "deezer_link"
    t.string "spotify_link"
    t.string "instagram_link"
    t.string "twitter_link"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_profiles_on_user_id"
  end

  create_table "questions", force: :cascade do |t|
    t.integer "game_id", null: false
    t.string "lyric_snippet"
    t.json "choices"
    t.integer "correct_index"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_track_id", null: false
    t.index ["game_id"], name: "index_questions_on_game_id"
    t.index ["user_track_id"], name: "index_questions_on_user_track_id"
  end

  create_table "questions_user_tracks", id: false, force: :cascade do |t|
    t.integer "question_id", null: false
    t.integer "user_track_id", null: false
  end

  create_table "user_tracks", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "spotify_id"
    t.string "name"
    t.string "artist"
    t.string "album"
    t.string "preview_url"
    t.string "image_url"
    t.string "spotify_url"
    t.datetime "added_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "duration_ms"
    t.boolean "explicit"
    t.string "isrc"
    t.integer "track_number"
    t.integer "popularity"
    t.text "available_markets"
    t.text "lyrics"
    t.index ["user_id"], name: "index_user_tracks_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "provider", limit: 50, default: "", null: false
    t.string "uid", limit: 50, default: "", null: false
    t.string "name"
    t.string "image_url"
    t.string "spotify_token"
    t.string "spotify_refresh_token"
    t.text "spotify_hash"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "answers", "game_players"
  add_foreign_key "answers", "questions"
  add_foreign_key "answers", "users"
  add_foreign_key "game_players", "games"
  add_foreign_key "game_players", "users"
  add_foreign_key "profiles", "users"
  add_foreign_key "questions", "games"
  add_foreign_key "questions", "user_tracks"
  add_foreign_key "user_tracks", "users"
end
