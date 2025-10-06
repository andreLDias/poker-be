class AddLastActionPhaseToPlayerHands < ActiveRecord::Migration[7.2]
  def change
    add_column :player_hands, :last_action_phase, :integer
  end
end
