class AddCurrentBetToGames < ActiveRecord::Migration[7.2]
  def change
    add_column :games, :current_bet, :integer
  end
end
