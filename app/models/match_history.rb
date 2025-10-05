class MatchHistory < ApplicationRecord
  belongs_to :room
  belongs_to :winner, class_name: "Player", optional: true
end
