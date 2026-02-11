import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_client/components/background.dart';
import 'package:flutter_client/components/bird.dart';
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
      home: const MainMenu(),
    );
  }
}

class MainMenu extends StatefulWidget {
  const MainMenu({super.key});

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> {
  BirdColor selectedBird = BirdColor.blue;
  BackgroundTheme selectedTheme = BackgroundTheme.day;

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              selectedTheme == BackgroundTheme.day 
                  ? 'assets/images/background.png' 
                  : 'assets/images/background_night.png'
            ),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Title
              Image.asset(
                'assets/images/label_flappy_bird.png', 
                width: screenSize.width * 0.7, // 70% of screen width
                fit: BoxFit.contain,
              ), 
              
              const SizedBox(height: 50),
              
              // Bird Selection
              const Text('Select Bird', style: TextStyle(fontFamily: 'FlappyFont', fontSize: 24, color: Colors.white, shadows: [Shadow(color: Colors.black, offset: Offset(2,2))])),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: BirdColor.values.map((bird) {
                  final isSelected = selectedBird == bird;
                  final colorName = bird.toString().split('.').last;
                  return GestureDetector(
                    onTap: () => setState(() => selectedBird = bird),
                    child: Container(
                      margin: const EdgeInsets.all(8),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        border: isSelected ? Border.all(color: Colors.white, width: 3) : null,
                        borderRadius: BorderRadius.circular(8),
                        color: isSelected ? Colors.black26 : Colors.transparent,
                      ),
                      child: Image.asset(
                        'assets/images/bird_${colorName}_1.png', 
                        width: 50, // Fixed larger size
                        height: 35,
                        fit: BoxFit.contain,
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              // Map Selection
              const Text('Select Map', style: TextStyle(fontFamily: 'FlappyFont', fontSize: 24, color: Colors.white, shadows: [Shadow(color: Colors.black, offset: Offset(2,2))])),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: BackgroundTheme.values.map((theme) {
                  final isSelected = selectedTheme == theme;
                  final themeName = theme.toString().split('.').last.toUpperCase();
                  return GestureDetector(
                    onTap: () => setState(() => selectedTheme = theme),
                    child: Container(
                      margin: const EdgeInsets.all(8),
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24), // Larger touch area
                      decoration: BoxDecoration(
                        border: isSelected ? Border.all(color: Colors.white, width: 3) : null,
                        borderRadius: BorderRadius.circular(8),
                        color: isSelected ? Colors.green : Colors.grey,
                      ),
                      child: Text(
                        themeName,
                        style: const TextStyle(
                          fontFamily: 'PixelFont',
                          fontSize: 20, // Larger text
                          color: Colors.white,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const Spacer(),

              // Play Button
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => GameScreen(
                        birdColor: selectedBird,
                        backgroundTheme: selectedTheme,
                      ),
                    ),
                  );
                },
                child: Image.asset(
                  'assets/images/button_play_normal.png',
                  width: screenSize.width * 0.35, // 35% of screen width
                  fit: BoxFit.contain,
                ),
              ),
              
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }
}

class GameScreen extends StatefulWidget {
  final BirdColor birdColor;
  final BackgroundTheme backgroundTheme;

  const GameScreen({
    super.key,
    required this.birdColor,
    required this.backgroundTheme,
  });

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
    game = FlappyGame(
      birdColor: widget.birdColor, 
      backgroundTheme: widget.backgroundTheme
    );
    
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
    final screenSize = MediaQuery.of(context).size;
    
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
                       Image.asset(
                         'assets/images/label_get_ready.png',
                         width: screenSize.width * 0.6,
                         fit: BoxFit.contain,
                       ),
                       const SizedBox(height: 20),
                       Image.asset(
                         'assets/images/instructions.png',
                         width: screenSize.width * 0.4,
                         fit: BoxFit.contain,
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
                      Image.asset(
                        'assets/images/label_game_over.png',
                        width: screenSize.width * 0.7,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 30),
                      
                      // Score Board
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Image.asset(
                            'assets/images/panel_score.png',
                            width: screenSize.width * 0.8,
                            fit: BoxFit.contain,
                          ),
                          Positioned(
                            right: screenSize.width * 0.8 * 0.15, // Approx relative to image width
                            top: screenSize.width * 0.8 * 0.35,
                            child: Text(
                              '$score',
                              style: const TextStyle(
                                fontFamily: 'FlappyFont',
                                fontSize: 40, // Increased font size
                                color: Colors.white,
                                shadows: [Shadow(color: Colors.black, offset: Offset(2,2))]
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 30),
                      
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Menu Button
                           GestureDetector(
                            onTap: () {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(builder: (context) => const MainMenu())
                              );
                            },
                            child: Image.asset(
                              'assets/images/button_menu.png',
                              width: screenSize.width * 0.3,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(width: 20),
                          // Play Button
                          GestureDetector(
                            onTap: () {
                              // Restart Game
                              setState(() {
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (context) => GameScreen(
                                      birdColor: widget.birdColor,
                                      backgroundTheme: widget.backgroundTheme,
                                    ),
                                  ),
                                );
                              });
                            },
                            child: Image.asset(
                              'assets/images/button_ok.png',
                              width: screenSize.width * 0.3,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ],
                      )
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

