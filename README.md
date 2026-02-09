# Flappy Bird Clone with Flutter & Flame

A faithful recreation of the classic Flappy Bird game using Flutter and the Flame game engine. This project demonstrates how to build a 2D infinite runner with physics, collision detection, and audio.

## Features

-   **Classic Gameplay**: Familiar gravity and jumping mechanics.
-   **Infinite Scrolling**: seamless parallax background and ground scrolling.
-   **Collision Detection**: Pixel-perfect collision with pipes and ground.
-   **Score System**: dynamic scoring and high score tracking (session based).
-   **Audio Effects**: Sound effects for jumping, scoring, and collisions using `flame_audio` pools for low latency.
-   **Multiplayer Ready**: (In Progress) Foundation laid for WebSocket-based multiplayer.

## Tech Stack

-   **Framework**: [Flutter](https://flutter.dev/)
-   **Game Engine**: [Flame](https://flame-engine.org/)
-   **Audio**: [Flame Audio](https://pub.dev/packages/flame_audio)

## specific Implementation Details

-   **Game Loop**: Implemented using `FlameGame` with `TapCallbacks` and `KeyboardEvents`.
-   **Components**: Custom components for `Bird`, `Pipe`, `Ground`, and `Background`.
-   **Assets**: Pixel art assets and retro sound effects.

## Getting Started

1.  **Clone the repository**
    ```bash
    git clone https://github.com/Ryusaaa/flappy-bird-flutter-with-flame.git
    cd flappy-bird-flutter-with-flame
    ```

2.  **Install dependencies**
    ```bash
    flutter pub get
    ```

3.  **Run the game**
    ```bash
    flutter run
    ```

## Controls

-   **Tap** or **Spacebar**: Jump / Start Game / Restart

## Assets

Assets used in this project are for educational purposes.

## License

MIT
