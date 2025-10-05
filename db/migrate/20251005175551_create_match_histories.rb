class CreateMatchHistories < ActiveRecord::Migration[7.2]
  def change
    create_table :match_histories do |t|
      t.references :room, null: false, foreign_key: true
      t.integer :winner_id
      t.integer :pot
      t.string :hand_type
      t.json :final_cards

      t.timestamps
    end
  end
end
