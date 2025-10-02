# Helper method to generate community cards
def generate_community_cards
  suits = %w[s h c d]
  ranks = %w[A 2 3 4 5 6 7 8 9 10 J Q K]

  cards = []
  (3..5).to_a.sample.times do
    card = ranks.sample + suits.sample
    cards << card unless cards.include?(card)
  end
  cards
end

# Helper method to generate player cards
def generate_player_cards
  suits = %w[s h c d]
  ranks = %w[A 2 3 4 5 6 7 8 9 10 J Q K]

  cards = []
  2.times do
    card = ranks.sample + suits.sample
    cards << card unless cards.include?(card)
  end
  cards
end

# Clear existing data
PlayerHand.destroy_all
Game.destroy_all
RoomPlayer.destroy_all
Room.destroy_all
Player.destroy_all

puts "Creating players..."

# Create players with fake data
created_players = []
20.times do
  player = Player.create!(
    name: Faker::Name.name,
    chips: Faker::Number.between(from: 500, to: 5000)
  )
  created_players << player
end

puts "Created #{created_players.count} players"

puts "Creating rooms..."

# Create rooms with fake data
created_rooms = []
10.times do
  room = Room.create!(
    name: Faker::Game.title + " Table",
    max_players: Faker::Number.between(from: 2, to: 8),
    status: [ :waiting, :in_progress, :finished ].sample
  )
  created_rooms << room
end

puts "Created #{created_rooms.count} rooms"

puts "Creating room players..."

# Add players to rooms randomly
created_rooms.each do |room|
  # Randomly assign 1 to max_players players to each room
  num_players = Faker::Number.between(from: 1, to: room.max_players)
  selected_players = created_players.sample(num_players)

  selected_players.each_with_index do |player, index|
    RoomPlayer.create!(
      room: room,
      player: player,
      position: index + 1
    )
  end
end

puts "Created #{RoomPlayer.count} room players"

puts "Creating games..."

# Create games for rooms that have players and are in_progress or finished
created_games = []
rooms_with_players = created_rooms.select { |room| room.players.any? }

rooms_with_players.sample(5).each do |room|
  game = Game.create!(
    room: room,
    phase: [ :pre_flop, :flop, :turn, :river, :showdown ].sample,
    community_cards: generate_community_cards,
    pot: Faker::Number.between(from: 100, to: 5000),
    current_player: room.players.sample
  )
  created_games << game
end

puts "Created #{created_games.count} games"

puts "Creating player hands..."

# Create player hands for all games
created_games.each do |game|
  game.room.players.each do |player|
    PlayerHand.create!(
      game: game,
      player: player,
      cards: generate_player_cards
    )
  end
end

puts "Created #{PlayerHand.count} player hands"

puts "Seeds completed successfully!"
puts "Summary:"
puts "- #{Player.count} players"
puts "- #{Room.count} rooms"
puts "- #{RoomPlayer.count} room players"
puts "- #{Game.count} games"
puts "- #{PlayerHand.count} player hands"
