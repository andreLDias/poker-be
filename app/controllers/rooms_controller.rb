class RoomsController < ApplicationController
  # GET /rooms
  def index
    rooms = Room.all
    render json: rooms
  end

  # GET /rooms/:id
  def show
    room = Room.find(params[:id])
    render json: room
  end

  # POST /rooms
  def create
    room = Room.new(room_params)
    if room.save
      render json: room, status: :created
    else
      render json: { errors: room.errors }, status: :unprocessable_entity
    end
  end

  private

  def room_params
    params.require(:room).permit(:name, :max_players)
  end
end
