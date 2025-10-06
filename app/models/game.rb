class Game < ApplicationRecord
  belongs_to :room
  belongs_to :current_player, class_name: "Player", optional: true
  has_many :player_hands

  attribute :deck_cards, :json, default: []
  attribute :current_bet, :integer, default: 0

  enum :phase, { pre_flop: 0, flop: 1, turn: 2, river: 3, showdown: 4 }

  def all_players_acted_in_current_phase?
    active_player_hands = player_hands.reject(&:folded?)
    return true if active_player_hands.empty?

    active_player_hands.all? { |hand| hand.acted_in_phase?(phase) }
  end

  def active_players
    room.players.reject do |player|
      PlayerHand.find_by(game: self, player: player)&.folded?
    end
  end
end
