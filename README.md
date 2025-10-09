# Poker API

An API for poker games. The frontend can be found [here](https://github.com/andreLDias/poker-fe).

Follow frontend instructions at `poker-fe`'s README.md

## Prerequisites

- Ruby 3.4.6 (RVM strongly recommended)
- PostgreSQL 12+
- Rails 7.2.2+

## Installation

1. **Clone the repository**

   ```bash
   git clone git@github.com:andreLDias/poker-be.git
   cd poker-be
   ```

2. **Install Ruby dependencies**

   ```bash
   bundle install
   ```

3. **Setup PostgreSQL**

   - Install PostgreSQL on your system

4. **Configure environment variables**
   WIP

5. **Setup the database**
   ```bash
   rails db:create
   rails db:migrate
   rails db:seed
   ```

## Running the Application

### Development

```bash
rails server
```

or

```bash
bundle exec rails server
```

The API will be available at `http://localhost:3000`

### Test Suite

```bash
# Run all tests
rails test
```

## API Endpoints

### Players

- `GET /players` - List all players
- `POST /players` - Create a new player
- `GET /players/:id` - Get player details
- `DELETE /players/:id` - Remove a player

### Rooms

- `GET /rooms` - List all rooms
- `POST /rooms` - Create a new room
- `GET /rooms/:id` - Get room details
- `POST /rooms/:id/join` - Join a room
- `POST /rooms/:id/leave` - Leave a room
- `GET /rooms/:id/match_histories` - Get match history for a room
- `POST /rooms/:id/start` - Start a game in the room
- `POST /rooms/:id/action` - Perform a game action (check, call, raise, fold)
- `GET /rooms/:id/player_hand` - Get player's hand in a room
- `POST /rooms/:id/next_phase` - Advance to next game phase
- `POST /rooms/:id/end` - End the current game

## Data Models

### Player

- `name` (string) - Player's display name
- `chips` (integer) - Current chip balance (default: 1000)

### Room

- `name` (string) - Room name
- `max_players` (integer) - Maximum number of players allowed
- `status` (enum) - Room status: waiting, in_progress, finished

### Game

- `room_id` (reference) - Associated room
- `phase` (enum) - Current game phase: pre_flop, flop, turn, river, showdown
- `community_cards` (json) - Cards on the table
- `pot` (integer) - Current pot size
- `current_player_id` (reference) - Player whose turn it is

### PlayerHand

- `game_id` (reference) - Associated game
- `player_id` (reference) - Player who owns the hand
- `cards` (json) - Player's hole cards

## Development

### Code Quality

```bash
# Run RuboCop for code style checking
bundle exec rubocop
```

### Postman collection

You can find a collection with all the endpoints at `docs/postman_collection.json`.

Open it with Postman to test endpoints.

### Database Management

```bash
# Create a new migration
rails generate migration MigrationName

# Run migrations
rails db:migrate

# Rollback last migration
rails db:rollback

# Reset database
rails db:reset

# Drop database
rails db:drop
```

## Database relations

![Database relations](docs/db_relation.png)

## Configuration

Postgres config can be found at `config/database.yml`.
