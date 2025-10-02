class CreateRooms < ActiveRecord::Migration[7.2]
  def change
    create_table :rooms do |t|
      t.string :name
      t.integer :max_players
      t.integer :status

      t.timestamps
    end
  end
end
