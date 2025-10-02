class Player < ApplicationRecord
  has_many :room_players
  has_many :rooms, through: :room_players
  has_many :player_hands

  validates :name, presence: true
  validates :chips, presence: true

  after_initialize :set_default_chips

  private

  def set_default_chips
    self.chips ||= 1000
  end
end
