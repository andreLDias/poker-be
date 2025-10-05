require "test_helper"
require "mocha/minitest"

class RoomsControllerTest < ActionDispatch::IntegrationTest
  fixtures :rooms, :players

  setup do
    @room = rooms(:one)
    @player1 = players(:one)
    @player2 = players(:two)
    @room.players << [ @player1, @player2 ]
  end

  test "should create room" do
    assert_difference("Room.count") do
      post rooms_url, params: { name: "Test Room", max_players: 6 }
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

  test "should start game with enough players" do
    room = Room.create(name: "Test Room", max_players: 6)
    playerOne = Player.create(name: "Test Player One")
    playerTwo = Player.create(name: "Test Player Two")
    post join_room_url(room), params: { player_id: playerOne.id }

    assert_response :ok

    post join_room_url(room), params: { player_id: playerTwo.id }

    assert_response :ok

    post start_room_url(room)

    assert_response :ok
    assert_includes response.body, "Game started"
  end

  test "should not start game when not enough players" do
    room = Room.create(name: "Test Room", max_players: 6)
    player = Player.create(name: "Test Player")
    post join_room_url(room), params: { player_id: player.id }

    assert_response :ok

    post start_room_url(room)

    assert_response :unprocessable_entity
    assert_includes response.body, "Need at least 2 players to start"
  end

  test "should not start game when game already started" do
    room = Room.create(name: "Test Room", max_players: 6)
    playerOne = Player.create(name: "Test Player One")
    playerTwo = Player.create(name: "Test Player Two")
    post join_room_url(room), params: { player_id: playerOne.id }
    post join_room_url(room), params: { player_id: playerTwo.id }

    assert_response :ok

    post start_room_url(room)

    assert_response :ok

    post start_room_url(room)

    assert_response :unprocessable_entity
    assert_includes response.body, "Game already started"
  end

  test "should get player hand" do
    room = Room.create(name: "Test Room", max_players: 6)
    playerOne = Player.create(name: "Test Player One")
    playerTwo = Player.create(name: "Test Player Two")
    post join_room_url(room), params: { player_id: playerOne.id }
    post join_room_url(room), params: { player_id: playerTwo.id }

    assert_response :ok

    post start_room_url(room)

    assert_response :ok

    get player_hand_room_url(room), params: { player_id: playerOne.id }

    assert_response :ok
    assert_includes response.body, "Test Player One"
  end

  test "should not get player hand when player not in room" do
    room = Room.create(name: "Test Room", max_players: 6)
    player = Player.create(name: "Test Player")

    get player_hand_room_url(room), params: { player_id: player.id }

    assert_response :not_found
  end

  test "should not get player hand when game not started" do
    room = Room.create(name: "Test Room", max_players: 6)
    player = Player.create(name: "Test Player")

    post join_room_url(room), params: { player_id: player.id }

    assert_response :ok

    get player_hand_room_url(room), params: { player_id: player.id }

    assert_response :unprocessable_entity
  end

  test "should distribute cards to all players when game starts" do
    room = Room.create(name: "Test Room", max_players: 6)
    player1 = Player.create(name: "Player 1")
    player2 = Player.create(name: "Player 2")

    room.players << [ player1, player2 ]

    post start_room_url(room)

    assert_response :success

    game = room.reload.game
    assert_equal 2, game.player_hands.count

    player1_hand = PlayerHand.find_by(player: player1)
    player2_hand = PlayerHand.find_by(player: player2)

    assert_equal 2, player1_hand.cards.size
    assert_equal 2, player2_hand.cards.size

    (player1_hand.cards + player2_hand.cards).each do |card|
      assert_match /\A(?:[2-9]|10|[JQKA])[HDCS]\z/, card
    end

    assert_equal "pre_flop", game.phase
  end

  test "should save deck state when game starts" do
    room = Room.create(name: "Test Room", max_players: 6)
    player1 = Player.create(name: "Player 1")
    player2 = Player.create(name: "Player 2")

    room.players << [ player1, player2 ]

    post start_room_url(room)

    assert_response :success

    game = room.reload.game

    assert_equal 48, game.deck_cards.size
    assert game.deck_cards.all? { |card| card.match(/\A(?:[2-9]|10|[JQKA])[HDCS]\z/) }
  end

  test "should use same deck across phases" do
    room = Room.create!(name: "Test Room", max_players: 6)
    player1 = Player.create!(name: "Player 1")
    player2 = Player.create!(name: "Player 2")
    room.players << [ player1, player2 ]

    post start_room_url(room)
    assert_response :success

    game = room.reload.game
    initial_deck_size = game.deck_cards.size

    post next_phase_room_url(room)
    assert_response :success

    game.reload
    flop_deck_size = game.deck_cards.size

    assert_equal 45, flop_deck_size
    assert_equal 3, initial_deck_size - flop_deck_size
  end
end
