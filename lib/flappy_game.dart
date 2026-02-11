import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'components/background.dart';
import 'components/bird.dart';
import 'components/ground.dart';
import 'components/pipe.dart';

enum GameState { ready, playing, gameOver }

class FlappyGame extends FlameGame with TapCallbacks, KeyboardEvents {
  late Bird bird;
  late ParallaxBackground background;
  late Ground ground;
  final List<Pipe> pipes = [];
  
  final BirdColor birdColor;
  final BackgroundTheme backgroundTheme;

  FlappyGame({
    required this.birdColor, 
    required this.backgroundTheme
  });

  int score = 0;
  GameState gameState = GameState.ready;
  final Random random = Random();

  double pipeSpawnTimer = 0;
  final double pipeSpawnInterval = 1.5;

  // Audio Pools
  AudioPool? wingSfx;
  AudioPool? pointSfx;
  AudioPool? hitSfx;
  AudioPool? dieSfx; // dieSfx is created but not used in gameOver currently, can use it.

  // Callbacks for Flutter UI
  VoidCallback? onGameOver;
  VoidCallback? onScoreUpdate;
  VoidCallback? onGameStart;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Initialize Audio Pools for lower latency
    wingSfx = await FlameAudio.createPool('sfx_wing.wav', maxPlayers: 4, minPlayers: 1);
    pointSfx = await FlameAudio.createPool('sfx_point.wav', maxPlayers: 4, minPlayers: 1);
    hitSfx = await FlameAudio.createPool('sfx_hit.wav', maxPlayers: 1, minPlayers: 1);
    dieSfx = await FlameAudio.createPool('sfx_die.wav', maxPlayers: 1, minPlayers: 1);

    // Add background first (lowest layer)
    background = ParallaxBackground(theme: backgroundTheme);
    background.priority = -1;
    add(background);

    // Add ground (above pipes)
    ground = Ground();
    ground.priority = 10;
    add(ground);

    // Add bird (top layer)
    bird = Bird(birdColor: birdColor);
    bird.priority = 20;
    add(bird);
  }

  void startGame() {
    if (gameState == GameState.ready || gameState == GameState.gameOver) {
      gameState = GameState.playing;
      score = 0;
      pipeSpawnTimer = 0;

      // Remove all pipes
      for (final pipe in pipes) {
        pipe.removeFromParent();
      }
      pipes.clear();

      // Reset components
      bird.reset();
      bird.jump();
      wingSfx?.start(); // Use pool safely
      ground.reset();

      onGameStart?.call();
    }
  }

  void _spawnPipe() {
    final double pipeGap = 160;
    final double minPipeHeight = 120;
    
    // Calculate available space
    final availableHeight = size.y - ground.groundHeight;
    final maxPipeHeight = availableHeight - pipeGap - minPipeHeight;
    
    // Random height for top pipe
    final topHeight = minPipeHeight + random.nextDouble() * (maxPipeHeight - minPipeHeight);

    final pipe = Pipe(
      pipeX: size.x + 50,
      topHeight: topHeight,
      gapSize: pipeGap,
    );
    pipe.priority = 5;
    
    add(pipe);
    pipes.add(pipe);
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (gameState != GameState.playing) return;

    // Spawn pipes
    pipeSpawnTimer += dt;
    if (pipeSpawnTimer >= pipeSpawnInterval) {
      pipeSpawnTimer = 0;
      _spawnPipe();
    }

    // Check ground collision
    if (bird.position.y + 12 >= ground.topY) {
      gameOver();
    }

    // Check ceiling collision
    if (bird.position.y - 12 <= 0) {
      bird.position.y = 12;
      bird.velocityY = 0;
    }

    // Update and check pipes
    final pipesToRemove = <Pipe>[];
    for (final pipe in pipes) {
      // Check scoring
      if (!pipe.scored && pipe.pipeX + pipe.pipeWidth < bird.position.x) {
        pipe.scored = true;
        score++;
        pointSfx?.start();
        onScoreUpdate?.call();
      }

      // Check collision
      if (bird.checkCollision(pipe.pipeX, pipe.topHeight, pipe.gapSize)) {
        gameOver();
      }

      // Remove off-screen pipes
      if (pipe.isOffScreen()) {
        pipesToRemove.add(pipe);
      }
    }

    for (final pipe in pipesToRemove) {
      pipe.removeFromParent();
      pipes.remove(pipe);
    }
  }

  void gameOver() {
    if (gameState == GameState.gameOver) return;
    
    gameState = GameState.gameOver;
    bird.isDead = true;
    dieSfx?.start();
    onGameOver?.call();
  }

  @override
  void onTapDown(TapDownEvent event) {
    _handleInput();
  }

  @override
  KeyEventResult onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.space) {
      _handleInput();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _handleInput() {
    if (gameState == GameState.ready) {
      startGame();
    } else if (gameState == GameState.playing) {
      bird.jump();
      wingSfx?.start();
    } else if (gameState == GameState.gameOver) {
      startGame();
    }
  }
}
