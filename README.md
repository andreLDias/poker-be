# README

This README would normally document whatever steps are necessary to get the
application up and running.

Things you may want to cover:

* Ruby version

* System dependencies

* Configuration

* Database creation

* Database initialization

* How to run the test suite

* Services (job queues, cache servers, search engines, etc.)

* Deployment instructions

<<<<<<< Updated upstream
* ...
=======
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
- `POST /rooms/:id/start` - Start a game in the room

### Games

- `GET /games` - List all games
- `POST /games` - Create a new game
- `GET /games/:id` - Get game details
- `POST /games/:id/action` - Perform a game action (check, call, raise, fold)
- `POST /games/:id/next_phase` - Advance to next game phase
- `POST /games/:id/end` - End the current game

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
```

## Configuration

Postgres config can be found at `config/database.yml`.

Environment-specific settings are located in `config/environments/`.
>>>>>>> Stashed changes
