# README for Admin Flutter App

## Overview

The Admin Flutter App is designed to manage multiple simultaneous games of the Prisoner's Dilemma. This application allows administrators to create new matches, generate unique codes for participants, and monitor ongoing matches in real-time.

## Features

- **Match Management**: Create new matches and manage existing ones.
- **Code Generation**: Generate unique codes for participants to join matches.
- **Real-time Monitoring**: Monitor the status of ongoing matches and view player decisions in real-time.

## Project Structure

- `lib/main.dart`: Entry point of the application.
- `lib/core/networking/api_client.dart`: HTTP client for backend communication.
- `lib/core/networking/socket_client.dart`: WebSocket client for real-time updates.
- `lib/features/match_management`: Contains all functionalities related to match creation and management.
- `lib/features/live_monitoring`: Contains functionalities for monitoring matches in real-time.
- `lib/shared/widgets`: Contains reusable widgets used throughout the application.

## Getting Started

1. **Clone the repository**:
   ```
   git clone <repository-url>
   cd prisoners-dilemma-platform/apps/admin_flutter_app
   ```

2. **Install dependencies**:
   ```
   flutter pub get
   ```

3. **Run the application**:
   ```
   flutter run
   ```

## Development

- Ensure you have Flutter installed on your machine.
- Follow the Dart and Flutter best practices for coding and structuring your application.
- Use the provided API endpoints in the backend for match management and monitoring.

## Testing

- Unit tests and widget tests are located in the `test` directory.
- Run tests using:
  ```
  flutter test
  ```

## License

This project is licensed under the MIT License. See the LICENSE file for details.