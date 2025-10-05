require "test_helper"

class MatchHistoryTest < ActiveSupport::TestCase
  test "should create match history" do
    room = Room.create!(name: "Test Room", max_players: 6)
    winner = Player.create!(name: "Winner Player")

    match_history = MatchHistory.new(
      room: room,
      winner_id: winner.id,
      pot: 200,
      hand_type: "Pair",
      final_cards: {
        winner_cards: [ "2H", "2D" ],
        community_cards: [ "KC", "QS", "JH", "8D", "5S" ]
      }
    )

    assert match_history.save
  end

  test "should not create match history without required fields" do
    match_history = MatchHistory.new
    assert_not match_history.save
  end
end
