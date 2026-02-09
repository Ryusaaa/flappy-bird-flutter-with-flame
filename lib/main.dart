import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_client/flappy_game.dart';

void main() => runApp(const FlappyBirdApp());

class FlappyBirdApp extends StatelessWidget {
  const FlappyBirdApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flappy Bird',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'PixelFont',
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late FlappyGame game;
  GameState currentState = GameState.ready;
  int score = 0;

  @override
  void initState() {
    super.initState();
    game = FlappyGame();
    
    game.onScoreUpdate = () {
      if (mounted) {
        setState(() {
          score = game.score;
        });
      }
    };
    
    game.onGameOver = () {
      if (mounted) {
        setState(() {
          currentState = GameState.gameOver;
        });
      }
    };
    
    game.onGameStart = () {
      if (mounted) {
        setState(() {
          currentState = GameState.playing;
          score = 0;
        });
      }
    };
  }

  void _handleTap() {
    if (currentState == GameState.ready || currentState == GameState.gameOver) {
      game.startGame();
    } else if (currentState == GameState.playing) {
      game.bird.jump();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTapDown: (_) => _handleTap(),
        behavior: HitTestBehavior.opaque,
        child: Stack(
          children: [
            // Game
            GameWidget(game: game),

            // Score (when playing)
            if (currentState == GameState.playing)
              SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 50),
                    child: Text(
                      '$score',
                      style: const TextStyle(
                        fontFamily: 'FlappyFont', // Use Flappy font
                        fontSize: 60,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            blurRadius: 0,
                            color: Colors.black,
                            offset: Offset(3, 3),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            // Ready overlay
            if (currentState == GameState.ready)
              Container(
                color: Colors.black.withOpacity(0.3),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                       const Text(
                        'FLAPPY BIRD',
                        style: TextStyle(
                          fontFamily: 'FlappyFont',
                          fontSize: 50,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              blurRadius: 0,
                              color: Colors.black,
                              offset: Offset(4, 4),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Get Ready!',
                        style: TextStyle(
                          fontFamily: 'FlappyFont',
                          fontSize: 30,
                          color: Colors.orange,
                          shadows: [
                            Shadow(
                              blurRadius: 0,
                              color: Colors.black,
                              offset: Offset(2, 2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 50),
                      // Instruction image or text
                      const Text(
                        'Tap to Jump',
                        style: TextStyle(fontFamily: 'PixelFont', fontSize: 16, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),

            // Game Over overlay
            if (currentState == GameState.gameOver)
              Container(
                color: Colors.black.withOpacity(0.5),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'GAME OVER',
                        style: TextStyle(
                          fontFamily: 'FlappyFont',
                          fontSize: 50,
                          color: Colors.red,
                          shadows: [
                            Shadow(
                              blurRadius: 0,
                              color: Colors.black,
                              offset: Offset(4, 4),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                      Container(
                        width: 200,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDED895), // Beige/Goldish color
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF543847), width: 4),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'SCORE',
                              style: TextStyle(
                                fontFamily: 'FlappyFont',
                                fontSize: 20,
                                color: Color(0xFFE96D3B),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$score',
                              style: const TextStyle(
                                fontFamily: 'FlappyFont',
                                fontSize: 40,
                                color: Colors.white,
                                shadows: [
                                   Shadow(
                                    blurRadius: 0,
                                    color: Colors.black,
                                    offset: Offset(2, 2),
                                  ),
                                ]
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green, // Start button color
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: const [
                             BoxShadow(
                               color: Colors.black26, 
                               offset: Offset(0, 4), 
                               blurRadius: 0
                             )
                          ]
                        ),
                        child: const Text(
                          'PLAY AGAIN',
                          style: TextStyle(
                            fontFamily: 'PixelFont',
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
