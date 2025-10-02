class CreateGames < ActiveRecord::Migration[7.2]
  def change
    create_table :games do |t|
      t.references :room, null: false, foreign_key: true
      t.integer :phase, default: 0
      t.json :community_cards, default: []
      t.integer :pot, default: 0
      t.references :current_player, foreign_key: { to_table: :players }
      t.timestamps
    end
  end
end
