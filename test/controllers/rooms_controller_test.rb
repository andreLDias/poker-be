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

  CARD_REGEX = /\A[2-9TJQKA][HDCS]\z/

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

    response_data = JSON.parse(response.body)
    assert_equal false, response_data["folded"]
  end

  test "should get player hand with folded cards" do
    room = Room.create(name: "Test Room", max_players: 6)
    playerOne = Player.create(name: "Test Player One")
    playerTwo = Player.create(name: "Test Player Two")

    post join_room_url(room), params: { player_id: playerOne.id }
    post join_room_url(room), params: { player_id: playerTwo.id }

    post start_room_url(room)

    post action_room_url(room), params: {
      player_id: playerOne.id,
      player_action: "fold"
    }

    get player_hand_room_url(room), params: { player_id: playerOne.id }

    assert_response :ok
    assert_includes response.body, "Test Player"

    response_data = JSON.parse(response.body)
    assert_equal true, response_data["folded"]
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
      assert_match CARD_REGEX, card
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
    assert game.deck_cards.all? { |card| card.match(CARD_REGEX) }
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

  test "should end game and determine winner with pair" do
  room = Room.create!(name: "Test Room", max_players: 6)
  player1 = Player.create!(name: "Player 1")
  player2 = Player.create!(name: "Player 2")
  room.players << [ player1, player2 ]

  post start_room_url(room)
  assert_response :success

  game = room.reload.game

  player1_hand = PlayerHand.find_by(game: game, player: player1)
  player2_hand = PlayerHand.find_by(game: game, player: player2)

  player1_hand ||= PlayerHand.create!(game: game, player: player1, cards: [])
  player2_hand ||= PlayerHand.create!(game: game, player: player2, cards: [])

  player1_hand.update!(cards: [ "2H", "2D" ]) # Pair
  player2_hand.update!(cards: [ "3C", "4S" ]) # High card

  game.update!(
    phase: :river,
    community_cards: [ "KC", "QS", "JH", "8D", "5S" ],
    pot: 200
  )

  post end_room_url(room)
  assert_response :success

  response_data = JSON.parse(response.body)
  assert_equal "Pair", response_data["winner"]["hand"]
  assert_equal player1.id, response_data["winner"]["player_id"]
end

test "should end game and determine winner with flush" do
  room = Room.create!(name: "Test Room", max_players: 6)
  player1 = Player.create!(name: "Player 1")
  player2 = Player.create!(name: "Player 2")
  room.players << [ player1, player2 ]

  post start_room_url(room)
  game = room.reload.game

  player1_hand = PlayerHand.find_by(game: game, player: player1)
  player2_hand = PlayerHand.find_by(game: game, player: player2)

  player1_hand ||= PlayerHand.create!(game: game, player: player1, cards: [])
  player2_hand ||= PlayerHand.create!(game: game, player: player2, cards: [])

  player1_hand.update!(cards: [ "2H", "5H" ]) # Flush
  player2_hand.update!(cards: [ "AC", "AD" ]) # Pair

  game.update!(
    phase: :river,
    community_cards: [ "8H", "JH", "AH", "3H", "4S" ],
    pot: 300
  )

  post end_room_url(room)
  assert_response :success

  response_data = JSON.parse(response.body)
  assert_equal "Flush", response_data["winner"]["hand"]
  assert_equal player1.id, response_data["winner"]["player_id"]
end

  test "should not end game if not at river phase" do
    room = Room.create!(name: "Test Room", max_players: 6)
    player1 = Player.create!(name: "Player 1")
    player2 = Player.create!(name: "Player 2")
    room.players << [ player1, player2 ]

    post start_room_url(room)
    game = room.reload.game
    game.update!(phase: :flop)

    post end_room_url(room)

    assert_response :unprocessable_entity
    assert_includes response.body, "Game can only end after river phase"
  end

  test "should not end game if no game in progress" do
    room = Room.create!(name: "Test Room", max_players: 6)

    post end_room_url(room)

    assert_response :unprocessable_entity
    assert_includes response.body, "No game in progress"
  end

  test "should handle tie with high card" do
    room = Room.create!(name: "Test Room", max_players: 6)
    player1 = Player.create!(name: "Player 1")
    player2 = Player.create!(name: "Player 2")
    room.players << [ player1, player2 ]

    post start_room_url(room)
    game = room.reload.game

    PlayerHand.where(game: game, player: player1).update_all(cards: [ "AH", "2D" ]) # High card (Ace)
    PlayerHand.where(game: game, player: player2).update_all(cards: [ "KC", "QD" ]) # High card (King)
    game.update!(
      phase: :river,
      community_cards: [ "9C", "7S", "3H", "4D", "6S" ],
      pot: 100
    )

    post end_room_url(room)

    assert_response :success

    response_data = JSON.parse(response.body)

    assert_equal player1.id, response_data["winner"]["player_id"]
    assert_equal "High card", response_data["winner"]["hand"]
  end

  test "should process check action" do
    room = Room.create!(name: "Test Room", max_players: 6)
    player1 = Player.create!(name: "Player 1", chips: 1000)
    player2 = Player.create!(name: "Player 2", chips: 1000)
    room.players << [ player1, player2 ]

    post start_room_url(room)
    game = room.reload.game
    game.update!(current_player: player1)

    post action_room_url(room.id), params: { player_id: player1.id, player_action: "check" }

    assert_response :success
    assert_includes response.body, "Action performed successfully"
  end

  test "should process raise action" do
    room = Room.create!(name: "Test Room", max_players: 6)
    player1 = Player.create!(name: "Player 1", chips: 1000)
    player2 = Player.create!(name: "Player 2", chips: 1000)
    room.players << [ player1, player2 ]

    post start_room_url(room)
    game = room.reload.game
    game.update!(current_player: player1)

    post action_room_url(room.id), params: {
      player_id: player1.id,
      player_action: "raise",
      amount: 50
    }

    assert_response :success
    game.reload

    assert_equal 50, game.pot
    assert_equal 950, player1.reload.chips
  end

  test "should process call action" do
    room = Room.create!(name: "Test Room", max_players: 6)
    player1 = Player.create!(name: "Player 1", chips: 1000)
    player2 = Player.create!(name: "Player 2", chips: 1000)
    room.players << [ player1, player2 ]

    post start_room_url(room)
    game = room.reload.game
    game.update!(current_player: player1, current_bet: 50)

    post action_room_url(room.id), params: {
      player_id: player1.id,
      player_action: "call"
    }

    assert_response :success
    game.reload

    assert_equal 50, game.pot
    assert_equal 950, player1.reload.chips
  end

  test "should not allow action when not player turn" do
    room = Room.create!(name: "Test Room", max_players: 6)
    player1 = Player.create!(name: "Player 1", chips: 1000)
    player2 = Player.create!(name: "Player 2", chips: 1000)
    room.players << [ player1, player2 ]

    post start_room_url(room)
    game = room.reload.game
    game.update!(current_player: player1)

    post action_room_url(room.id), params: { player_id: player2.id, player_action: "check" }

    assert_response :unprocessable_entity
    assert_includes response.body, "Not your turn"
  end

  test "should save match history when game ends" do
    room = Room.create!(name: "Test Room", max_players: 6)
    player1 = Player.create!(name: "Player 1")
    player2 = Player.create!(name: "Player 2")
    room.players << [ player1, player2 ]

    post start_room_url(room)
    game = room.reload.game

    player1_hand = PlayerHand.find_by(game: game, player: player1)
    player2_hand = PlayerHand.find_by(game: game, player: player2)

    player1_hand.update!(cards: [ "2H", "2D" ])
    player2_hand.update!(cards: [ "3C", "4S" ])
    game.update!(
      phase: :river,
      community_cards: [ "KC", "QS", "JH", "8D", "5S" ],
      pot: 200
    )

    assert_difference "MatchHistory.count", 1 do
      post end_room_url(room)
    end

    assert_response :success

    match_history = MatchHistory.last

    assert_equal room.id, match_history.room_id
    assert_equal player1.id, match_history.winner_id
    assert_equal 200, match_history.pot
    assert_equal "Pair", match_history.hand_type
  end

  test "should automatically advance to next phase when all players acted" do
    room = Room.create(name: "Test Room", max_players: 3)
    player1 = Player.create(name: "Player 1", chips: 1000)
    player2 = Player.create(name: "Player 2", chips: 1000)
    player3 = Player.create(name: "Player 3", chips: 1000)

    room.players << [ player1, player2, player3 ]

    post start_room_url(room)
    game = room.game

    assert_equal "pre_flop", game.phase

    post action_room_url(room), params: { player_id: player1.id, player_action: "check" }
    assert_response :ok
    assert_equal "pre_flop", game.reload.phase

    post action_room_url(room), params: { player_id: player2.id, player_action: "check" }
    assert_response :ok
    assert_equal "pre_flop", game.reload.phase

    post action_room_url(room), params: { player_id: player3.id, player_action: "check" }
    assert_response :ok
    assert_equal "flop", game.reload.phase
  end

  test "should not advance phase when not all players acted" do
    room = Room.create(name: "Test Room", max_players: 3)
    player1 = Player.create(name: "Player 1", chips: 1000)
    player2 = Player.create(name: "Player 2", chips: 1000)
    player3 = Player.create(name: "Player 3", chips: 1000)

    room.players << [ player1, player2, player3 ]

    post start_room_url(room)
    game = room.game

    assert_equal "pre_flop", game.phase

    post action_room_url(room), params: { player_id: player1.id, player_action: "check" }
    assert_response :ok
    assert_equal "pre_flop", game.reload.phase

    post action_room_url(room), params: { player_id: player2.id, player_action: "check" }
    assert_response :ok
    assert_equal "pre_flop", game.reload.phase
  end

  test "should advance phase after fold when only one player remains" do
    room = Room.create(name: "Test Room", max_players: 3)
    player1 = Player.create(name: "Player 1", chips: 1000)
    player2 = Player.create(name: "Player 2", chips: 1000)
    player3 = Player.create(name: "Player 3", chips: 1000)

    room.players << [ player1, player2, player3 ]

    post start_room_url(room)
    game = room.game

    assert_equal "pre_flop", game.phase

    post action_room_url(room), params: { player_id: player1.id, player_action: "fold" }
    assert_response :ok

    post action_room_url(room), params: { player_id: player2.id, player_action: "fold" }
    assert_response :ok

    post action_room_url(room), params: { player_id: player3.id, player_action: "check" }
    assert_response :ok
    assert_equal "flop", game.reload.phase
  end

  test "should reset betting round when advancing phase" do
    room = Room.create(name: "Test Room", max_players: 2)
    player1 = Player.create(name: "Player 1", chips: 1000)
    player2 = Player.create(name: "Player 2", chips: 1000)

    room.players << [ player1, player2 ]

    post start_room_url(room)
    game = room.game

    post action_room_url(room), params: { player_id: player1.id, player_action: "check" }
    post action_room_url(room), params: { player_id: player2.id, player_action: "check" }

    assert_equal "flop", game.reload.phase
    assert_equal 0, game.current_bet

    player_hands = game.player_hands
    player_hands.each do |hand|
      assert_nil hand.last_action_phase
    end
  end

  test "should transfer pot to winner when game ends" do
    room = Room.create(name: "Test Room", max_players: 2)
    player1 = Player.create(name: "Player 1", chips: 1000)
    player2 = Player.create(name: "Player 2", chips: 1000)

    room.players << [ player1, player2 ]

    post start_room_url(room)
    game = room.game

    post action_room_url(room), params: { player_id: player1.id, player_action: "raise", amount: 100 }
    post action_room_url(room), params: { player_id: player2.id, player_action: "call" }

    assert_equal 200, game.reload.pot

    post next_phase_room_url(room)
    post next_phase_room_url(room)
    post next_phase_room_url(room)

    post end_room_url(room)

    winner = Player.find(JSON.parse(response.body)["winner"]["player_id"])
    assert_equal 1100, winner.chips
    assert_equal 0, game.reload.pot
  end
end
