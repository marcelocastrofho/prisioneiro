# README for the Backend of the Prisoner's Dilemma Game

## Overview

This is the backend service for the Prisoner's Dilemma Game, which serves as the server-side component of the application. It handles the game logic, processes player moves, and calculates the results based on the game's rules.

## Technologies Used

- Node.js
- TypeScript
- Express.js
- Docker

## Project Structure

- `src/`: Contains the source code for the backend application.
  - `app.ts`: Entry point of the application, sets up the server and routes.
  - `routes/`: Contains route definitions for the game.
    - `game.routes.ts`: Defines routes for handling player moves and game results.
  - `controllers/`: Contains the logic for processing game actions.
    - `game.controller.ts`: Processes player moves and calculates results.
  - `types/`: Contains TypeScript type definitions used throughout the application.
    - `index.ts`: Defines request and response types.

## Installation

1. Clone the repository:
   ```
   git clone <repository-url>
   cd prisoners-dilemma-game/backend
   ```

2. Install dependencies:
   ```
   npm install
   ```

## Running the Application

You can run the backend application using Docker. Make sure you have Docker installed and running on your machine.

1. Build the Docker image:
   ```
   docker build -t prisoners-dilemma-backend .
   ```

2. Run the Docker container:
   ```
   docker run -p 3000:3000 prisoners-dilemma-backend
   ```

The backend will be accessible at `http://localhost:3000`.

## API Endpoints

- `POST /api/game/move`: Receives player moves and returns the result of the round.

## Testing

To run tests, ensure you have the necessary testing framework set up and execute the test command defined in `package.json`.

## Contributing

Contributions are welcome! Please open an issue or submit a pull request for any improvements or bug fixes.

## License

This project is licensed under the MIT License. See the LICENSE file for details.