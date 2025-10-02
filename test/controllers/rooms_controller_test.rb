require "test_helper"

class RoomsControllerTest < ActionDispatch::IntegrationTest
  test "should create room" do
    assert_difference("Room.count") do
      post rooms_url, params: { room: { name: "Test Room", max_players: 6 } }
    end
    assert_response :created
  end

  test "should join and leave room" do
    room = Room.create(name: "Test Room", max_players: 6)
    player = Player.create(name: "Test Player")
    post join_room_url(room), params: { player_id: player.id }
    assert_response :ok

    post leave_room_url(room), params: { player_id: player.id }
    assert_response :ok
  end

  test "should not join room when full" do
    room = Room.create(name: "Test Room", max_players: 1)
    playerOne = Player.create(name: "Test Player 1")
    playerTwo = Player.create(name: "Test Player 2")

    post join_room_url(room), params: { player_id: playerOne.id }
    assert_response :ok

    post join_room_url(room), params: { player_id: playerTwo.id }
    assert_response :unprocessable_entity
    assert_includes response.body, "Room is full"
  end

  test "should not join room when player already in room" do
    room = Room.create(name: "Test Room", max_players: 6)
    player = Player.create(name: "Test Player")

    post join_room_url(room), params: { player_id: player.id }
    assert_response :ok

    post join_room_url(room), params: { player_id: player.id }
    assert_response :unprocessable_entity
    assert_includes response.body, "Player already in room"
  end

  test "should not leave room when player not in room" do
    room = Room.create(name: "Test Room", max_players: 6)
    player = Player.create(name: "Test Player")

    post leave_room_url(room), params: { player_id: player.id }
    assert_response :unprocessable_entity
    assert_includes response.body, "Player is not in this room"
  end
end
