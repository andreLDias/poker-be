require "test_helper"

class PlayerTest < ActiveSupport::TestCase
  test "should create player with default chips" do
    player = Player.new(name: "Test Player")
    assert player.save

    assert_equal 1000, player.chips
  end

  test "should not create player without name" do
    player = Player.new

    assert_not player.valid?
  end
end
