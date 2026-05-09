# README for Player Flutter App

## Overview

The Player Flutter App is part of the Prisoner's Dilemma platform, designed to allow players to participate in multiple simultaneous games of the classic Prisoner's Dilemma. This application provides a user-friendly interface for players to join matches, make decisions, and view game outcomes in real-time.

## Features

- **Join Matches**: Players can enter a match code to join ongoing games.
- **Gameplay**: Players can make their choices (Cooperate or Betray) during the game.
- **Real-time Updates**: The app communicates with the backend to provide real-time updates on game status and outcomes.
- **Multiple Matches**: Players can participate in multiple matches simultaneously.

## Project Structure

- `lib/main.dart`: Entry point of the Flutter application.
- `lib/core/config/env.dart`: Environment configuration for the app.
- `lib/core/networking/api_client.dart`: HTTP client for backend communication.
- `lib/core/networking/socket_client.dart`: WebSocket client for real-time communication.
- `lib/features/match_join`: Contains logic and UI for joining matches.
- `lib/features/gameplay`: Contains logic and UI for gameplay.
- `lib/shared/widgets/app_button.dart`: Reusable button widget.

## Getting Started

1. **Clone the Repository**:
   ```
   git clone <repository-url>
   cd prisoners-dilemma-platform/apps/player_flutter_app
   ```

2. **Install Dependencies**:
   ```
   flutter pub get
   ```

3. **Run the Application**:
   ```
   flutter run
   ```

## Development

- Ensure you have Flutter installed and set up on your machine.
- Follow the guidelines for code structure and organization as per the Clean Architecture principles.

## Testing

- Run widget tests using:
   ```
   flutter test
   ```

## Contributing

Contributions are welcome! Please open an issue or submit a pull request for any improvements or bug fixes.

## License

This project is licensed under the MIT License. See the LICENSE file for details.