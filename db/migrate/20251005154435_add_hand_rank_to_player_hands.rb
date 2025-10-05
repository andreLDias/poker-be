class AddHandRankToPlayerHands < ActiveRecord::Migration[7.2]
  def change
    add_column :player_hands, :hand_rank, :integer
  end
end
