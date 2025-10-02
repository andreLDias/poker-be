class PlayersController < ApplicationController
  # GET /players
  def index
    players = Player.all
    render json: players
  end

  # GET /players/:id
  def show
    player = Player.find(params[:id])
    render json: player
  end

  # POST /players
  def create
    player = Player.new(player_params)
    player.chips = 1000

    if player.save
      render json: player, status: :created
    else
      render json: { errors: player.errors }, status: :unprocessable_entity
    end
  end

  # DELETE /players/:id
  def destroy
    player = Player.find(params[:id])
    player.destroy
    render json: { message: 'Player deleted successfully' }
  end

  private

  def player_params
    params.require(:player).permit(:name)
  end
end