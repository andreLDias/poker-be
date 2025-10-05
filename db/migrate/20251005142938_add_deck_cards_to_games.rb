class AddDeckCardsToGames < ActiveRecord::Migration[7.2]
  def change
    add_column :games, :deck_cards, :json
  end
end
