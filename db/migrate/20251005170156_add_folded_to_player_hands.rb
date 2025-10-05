class AddFoldedToPlayerHands < ActiveRecord::Migration[7.2]
  def change
    add_column :player_hands, :folded, :boolean
  end
end
