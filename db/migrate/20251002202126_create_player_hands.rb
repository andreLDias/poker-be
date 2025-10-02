class CreatePlayerHands < ActiveRecord::Migration[7.2]
  def change
    create_table :player_hands do |t|
      t.references :game, null: false, foreign_key: true
      t.references :player, null: false, foreign_key: true
      t.json :cards

      t.timestamps
    end
  end
end
