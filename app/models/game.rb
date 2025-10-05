class Game < ApplicationRecord
  belongs_to :room
  belongs_to :current_player, class_name: "Player", optional: true
  has_many :player_hands

  attribute :deck_cards, :json, default: []
  attribute :current_bet, :integer, default: 0

  enum :phase, { pre_flop: 0, flop: 1, turn: 2, river: 3, showdown: 4 }
end
