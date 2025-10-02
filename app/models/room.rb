class Room < ApplicationRecord
  has_many :room_players
  has_many :players, through: :room_players
  has_one :game

  enum :status, { waiting: 0, in_progress: 1, finished: 2 }

  validates :name, presence: true
  validates :max_players, presence: true
end
