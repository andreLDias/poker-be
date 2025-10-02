# Poker Texas Hold'em API

## Postman Collection

Import `docs/postman-collection.json` in Postman to test the API

## Endpoints

### Players

- `POST /players` - Create a new player
- `GET /players` - List all players
- `GET /players/:id` - Search a specific player
- `DELETE /players/:id` - Delete a player

### Rooms

- `POST /rooms` - Create a new room
- `GET /rooms` - List all rooms
- `POST /rooms/:id/join` - Join room
- `POST /rooms/:id/leave` - Leave room

### Game

- `POST /rooms/:id/start` - Start a game
- `POST /rooms/:id/action` - Add a player action
- `POST /rooms/:id/next-phase` - Next game phase
- `POST /rooms/:id/end` - End game
