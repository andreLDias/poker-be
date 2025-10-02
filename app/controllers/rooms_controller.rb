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

  private

  def room_params
    params.require(:room).permit(:name, :max_players)
  end

  def room_with_players(room)
    {
      id: room.id,
      name: room.name,
      max_players: room.max_players,
      current_players: room.players.map { |player| { id: player.id, name: player.name, chips: player.chips } }
    }
  end

  def join_params
    params.permit(:player_id)
  end

  def leave_params
    params.permit(:player_id)
  end
end
