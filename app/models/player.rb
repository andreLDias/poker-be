class Player < ApplicationRecord
  has_many :room_players
  has_many :rooms, through: :room_players
  has_many :player_hands
end