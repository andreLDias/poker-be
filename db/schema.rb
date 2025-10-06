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

ActiveRecord::Schema[7.2].define(version: 2025_10_06_222148) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "games", force: :cascade do |t|
    t.bigint "room_id", null: false
    t.integer "phase", default: 0
    t.json "community_cards", default: []
    t.integer "pot", default: 0
    t.bigint "current_player_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.json "deck_cards"
    t.integer "current_bet"
    t.index ["current_player_id"], name: "index_games_on_current_player_id"
    t.index ["room_id"], name: "index_games_on_room_id"
  end

  create_table "match_histories", force: :cascade do |t|
    t.bigint "room_id", null: false
    t.integer "winner_id"
    t.integer "pot"
    t.string "hand_type"
    t.json "final_cards"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["room_id"], name: "index_match_histories_on_room_id"
  end

  create_table "player_hands", force: :cascade do |t|
    t.bigint "game_id", null: false
    t.bigint "player_id", null: false
    t.json "cards"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "hand_rank"
    t.boolean "folded"
    t.integer "last_action_phase"
    t.index ["game_id"], name: "index_player_hands_on_game_id"
    t.index ["player_id"], name: "index_player_hands_on_player_id"
  end

  create_table "players", force: :cascade do |t|
    t.string "name"
    t.integer "chips", default: 1000
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "room_players", force: :cascade do |t|
    t.bigint "room_id", null: false
    t.bigint "player_id", null: false
    t.integer "position"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["player_id"], name: "index_room_players_on_player_id"
    t.index ["room_id"], name: "index_room_players_on_room_id"
  end

  create_table "rooms", force: :cascade do |t|
    t.string "name"
    t.integer "max_players"
    t.integer "status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "games", "players", column: "current_player_id"
  add_foreign_key "games", "rooms"
  add_foreign_key "match_histories", "rooms"
  add_foreign_key "player_hands", "games"
  add_foreign_key "player_hands", "players"
  add_foreign_key "room_players", "players"
  add_foreign_key "room_players", "rooms"
end
