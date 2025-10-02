class GamesController < ApplicationController
  # POST /rooms/:id/start
  def start
    room = Room.find(params[:room_id])
    game = room.create_game

    # TODO: Logic to start the game, distribute cards, etc.

    render json: { message: "Game started", game: game }
  end

  # POST /rooms/:id/action
  def action
    # TODO: Logic to actions (check, call, raise, fold)
  end

  # POST /games/:id/next-phase
  def next_phase
    game = Game.find(params[:game_id])
    game.advance_phase!

    render json: { phase: game.phase, community_cards: game.community_cards }
  end

  # POST /rooms/:id/end
  def end
    # TODO: Logic to showdown and determine winner
  end
end
