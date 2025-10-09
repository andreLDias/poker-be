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

  # GET /rooms/:id/match_histories
  def match_histories
    room = Room.find(params[:id])

    render json: room.match_histories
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

  # POST /rooms/:id/action
  def action
    room = Room.find(params[:id])
    game = room.game
    player = Player.find(action_params[:player_id])

    unless game
      return render json: { error: "No game in progress" }, status: :unprocessable_entity
    end

    unless game.current_player == player
      return render json: { error: "Not your turn" }, status: :unprocessable_entity
    end

    action_type = action_params[:player_action].to_s.downcase

    case action_type
    when "check"
      process_check(game, player)
    when "call"
      process_call(game, player)
    when "raise"
      process_raise(game, player, action_params[:amount])
    when "fold"
      process_fold(game, player)
    else
      return render json: { error: "Invalid action" }, status: :unprocessable_entity
    end

    unless response_body.present?
      mark_player_action(game, player)
      advance_turn(game, room.players)
    end

    unless performed?
      render json: {
        message: "Action performed successfully",
        game_state: {
          current_turn: game.current_player&.id,
          pot: game.pot,
          last_action: action_type
        }
      }
    end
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
    winner = Player.find(winner_info[:player_id])
    pot_amount = game.pot

    winner.update!(chips: winner.chips + pot_amount)
    game.update!(phase: :showdown, pot: 0)
    room.update!(status: :finished)

    MatchHistory.create!(
      room: room,
      winner_id: winner_info[:player_id],
      pot: pot_amount,
      hand_type: winner_info[:hand],
      final_cards: {
        winner_cards: winner_info[:cards],
        community_cards: game.community_cards
      }
    )

    render json: {
      winner: winner_info,
      pot: pot_amount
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
          folded: player_hand&.folded,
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
      community_cards: room.game&.community_cards,
      pot: room.game&.pot,
      current_turn: room.game&.current_player&.id,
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

  def action_params
    params.permit(:player_id, :player_action, :amount)
  end

  def process_check(game, player)
    if game.current_bet.to_i > 0
      render json: { error: "Cannot check when there is a current bet" }, status: :unprocessable_entity
    end

    nil
  end

  def process_call(game, player)
    current_bet = game.current_bet || 0
    player_bet = [ current_bet, player.chips ].min

    player.update!(chips: player.chips - player_bet)
    game.update!(pot: game.pot + player_bet)
  end

  def process_raise(game, player, amount)
    amount = amount.to_i

    if amount <= (game.current_bet || 0)
      return render json: { error: "Raise amount must be higher than current bet" }, status: :unprocessable_entity
    end

    if amount > player.chips
      return render json: { error: "Not enough chips" }, status: :unprocessable_entity
    end

    player.update!(chips: player.chips - amount)
    game.update!(
      pot: game.pot + amount,
      current_bet: amount
    )
  end

  def process_fold(game, player)
    player_hand = PlayerHand.find_by(game: game, player: player)
    player_hand&.update!(folded: true)
  end

  def mark_player_action(game, player)
    player_hand = PlayerHand.find_by(game: game, player: player)
    player_hand&.update!(last_action_phase: game.phase)
  end

  def advance_turn(game, players)
    active_players = game.active_players
    return if active_players.empty?

    current_index = active_players.index(game.current_player)
    if current_index.nil?
      game.update!(current_player: active_players.first)
    else
      next_index = (current_index + 1) % active_players.size
      game.update!(current_player: active_players[next_index])
    end

    if game.all_players_acted_in_current_phase?
      advance_to_next_phase(game)
    end
  end

  def advance_to_next_phase(game)
    deck = DeckService.new
    deck.instance_variable_set(:@cards, game.deck_cards)

    case game.phase
    when "pre_flop"
      advance_to_flop(game, deck)
    when "flop"
      advance_to_turn(game, deck)
    when "turn"
      advance_to_river(game, deck)
    end

    reset_betting_round(game)
  end

  def reset_betting_round(game)
    game.update!(current_bet: 0)
    game.player_hands.update_all(last_action_phase: nil)
  end
end
