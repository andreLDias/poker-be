class RoomsController < ApplicationController
  # GET /rooms
  def index
    rooms = Room.all
    render json: rooms.map { |room| room_with_players(room) }
  end

  # GET /rooms/:id
  def show
    room = Room.find(params[:id])
    render json: room_with_players(room)
  end

  # POST /rooms
  def create
    room = Room.new(room_params)

    if room.save
      render json: room_with_players(room), status: :created
    else
      render json: { errors: room.errors }, status: :unprocessable_entity
    end
  end

  # POST /rooms/:id/join
  def join
    room = Room.find(params[:id])
    player = Player.find(join_params[:player_id])

    if room.players.count >= room.max_players
      return render json: { error: "Room is full" }, status: :unprocessable_entity
    end

    if room.players.include?(player)
      return render json: { error: "Player already in room" }, status: :unprocessable_entity
    end

    room_player = RoomPlayer.create(room: room, player: player)

    if room_player.persisted?
      render json: { message: "Player joined successfully" }
    else
      render json: { error: room_player.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # POST /rooms/:id/leave
  def leave
    room = Room.find(params[:id])
    player = Player.find(leave_params[:player_id])

    unless room.players.include?(player)
      return render json: { error: "Player is not in this room" }, status: :unprocessable_entity
    end

    room_player = RoomPlayer.find_by(room: room, player: player)
    room_player.destroy

    render json: { message: "Player left successfully" }
  end

  # POST /rooms/:id/start
  def start
    room = Room.find(params[:id])

    if room.players.count < 2
      return render json: { error: "Need at least 2 players to start" }, status: :unprocessable_entity
    end

    if room.game.present?
      return render json: { error: "Game already started" }, status: :unprocessable_entity
    end

    game = room.create_game!(
      phase: :pre_flop,
      community_cards: [],
      pot: 0,
      deck_cards: []
    )

    distribute_cards(game, room.players)
    first_player = room.players.first
    game.update!(current_player: first_player)
    room.update!(status: :in_progress)

    render json: {
      message: "Game started",
      initial_state: {
        players: room.players.map { |player| player_state(player, game) },
        community_cards: game.community_cards,
        pot: game.pot,
        current_turn: first_player.id,
        game_phase: game.phase
      }
    }
  end

  # POST /rooms/:id/next_phase
  def next_phase
    room = Room.find(params[:id])
    game = room.game

    unless game
      return render json: { error: "No game in progress" }, status: :unprocessable_entity
    end

    deck = DeckService.new
    deck.instance_variable_set(:@cards, game.deck_cards)

    case game.phase
    when "pre_flop"
      advance_to_flop(game, deck)
    when "flop"
      advance_to_turn(game, deck)
    when "turn"
      advance_to_river(game, deck)
    when "river"
      return render json: { error: "Game is already at river phase" }, status: :unprocessable_entity
    end

    render json: {
      phase: game.phase,
      community_cards: game.community_cards,
      pot: game.pot
    }
  end

  # POST /rooms/:id/end
  def end
    room = Room.find(params[:id])
    game = room.game

    unless game
      return render json: { error: "No game in progress" }, status: :unprocessable_entity
    end

    unless game.river? || game.showdown?
      return render json: { error: "Game can only end after river phase" }, status: :unprocessable_entity
    end

    winner_info = determine_winner(game)

    game.update!(phase: :showdown)
    room.update!(status: :finished)

    render json: {
      winner: winner_info,
      pot: game.pot
    }
  end

  # GET /rooms/:id/player_hand?player_id=player_id
  def player_hand
    room = Room.find(params[:id])
    player = Player.find(params[:player_id])

    if room.players.include?(player)
      game = room.game

      if game.present?
        player_hand = PlayerHand.find_by(game: game, player: player)

        render json: {
          player: {
            id: player.id,
            name: player.name,
            chips: player.chips
          },
          cards: player_hand&.cards || [],
          game_phase: game.phase
        }
      else
        render json: { error: "No active game in this room" }, status: :unprocessable_entity
      end
    else
      render json: { error: "Player not in this room" }, status: :not_found
    end
  end

  private

  def room_params
    params.permit(:name, :max_players)
  end

  def room_with_players(room)
    {
      id: room.id,
      name: room.name,
      max_players: room.max_players,
      current_players: room.players.map { |player| { id: player.id, name: player.name, chips: player.chips } },
      game_phase: room.game&.phase
    }
  end

  def join_params
    params.permit(:player_id)
  end

  def leave_params
    params.permit(:player_id)
  end

  def distribute_cards(game, players)
    deck = DeckService.new

    players.each do |player|
      player_cards = deck.draw(2)

      PlayerHand.create!(
        game: game,
        player: player,
        cards: player_cards
      )
    end

    game.update!(deck_cards: deck.instance_variable_get(:@cards))
  end

  def player_state(player, game)
    player_hand = PlayerHand.find_by(game: game, player: player)
    {
      id: player.id,
      cards: player_hand&.cards || [],
      chips: player.chips
    }
  end

  def advance_to_flop(game, deck)
    flop_cards = deck.draw(3)
    game.update!(
      phase: :flop,
      community_cards: flop_cards,
      deck_cards: deck.instance_variable_get(:@cards)
    )
  end

  def advance_to_turn(game, deck)
    turn_card = deck.draw(1)
    game.update!(
      phase: :turn,
      community_cards: game.community_cards + turn_card,
      deck_cards: deck.instance_variable_get(:@cards)
    )
  end

  def advance_to_river(game, deck)
    river_card = deck.draw(1)
    game.update!(
      phase: :river,
      community_cards: game.community_cards + river_card,
      deck_cards: deck.instance_variable_get(:@cards)
    )
  end

  def determine_winner(game)
    evaluated_hands = game.player_hands.map do |player_hand|
      all_cards = player_hand.cards + game.community_cards
      hand_evaluation = PokerHandEvaluatorService.evaluate(all_cards)

      {
        player: player_hand.player,
        hand_evaluation: hand_evaluation,
        cards: player_hand.cards
      }
    end

    best_hand = evaluated_hands.max_by { |hand| hand[:hand_evaluation][:rank] }

    {
      player_id: best_hand[:player].id,
      player_name: best_hand[:player].name,
      hand: best_hand[:hand_evaluation][:hand_type].to_s.humanize,
      cards: best_hand[:cards]
    }
  end
end
