require "test_helper"

class RoomTest < ActiveSupport::TestCase
  test "should create room with default props" do
    max_players = Faker::Number.between(from: 2, to: 8)
    name = Faker::Game.title + " Table"

    room = Room.new(name: name, max_players: max_players)
    assert room.save

    assert_equal max_players, room.max_players
    assert_equal name, room.name
  end

  test "should not create room without name or max_players" do
    room = Room.new()

    assert_not room.valid?
  end
end
