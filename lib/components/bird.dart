import 'dart:math';

import 'package:flame/components.dart';

enum BirdColor { blue, red, orange }

class Bird extends SpriteAnimationComponent with HasGameReference {
  double velocityY = 0;
  final double gravity = 1200;
  final double jumpForce = -350;
  bool isDead = false;
  final BirdColor birdColor;

  Bird({required this.birdColor}) : super(size: Vector2(34, 24), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    final colorPrefix = birdColor.toString().split('.').last;
    
    // Load frames. Red only has 0 and 1. Others have 0, 1, 2.
    final sprite0 = await game.loadSprite('bird_${colorPrefix}_0.png');
    final sprite1 = await game.loadSprite('bird_${colorPrefix}_1.png');
    
    final List<Sprite> sprites = [sprite0, sprite1];
    
    if (birdColor != BirdColor.red) {
       final sprite2 = await game.loadSprite('bird_${colorPrefix}_2.png');
       sprites.add(sprite2);
       // Cycle 0, 1, 2, 1 for smooth flap
       animation = SpriteAnimation.spriteList(
         [sprite0, sprite1, sprite2, sprite1],
         stepTime: 0.1,
       );
    } else {
       // Red bird only has 0 and 1.
       // Cycle 0, 1, 0, 1 to maintain timing or just 0, 1
       animation = SpriteAnimation.spriteList(
         [sprite0, sprite1, sprite0, sprite1],
         stepTime: 0.1,
       );
    }
    
    position = Vector2(game.size.x * 0.3, game.size.y / 2);
  }

  void jump() {
    if (!isDead) {
      velocityY = jumpForce;
      angle = -pi / 6; 
    }
  }

  void reset() {
    position = Vector2(game.size.x * 0.3, game.size.y / 2);
    velocityY = 0;
    isDead = false;
    angle = 0;
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    if (isDead) {
       velocityY += gravity * dt;
       position.y += velocityY * dt;
       
       if (angle < pi / 2) {
         angle += 3 * dt;
       }
       return;
    }

    velocityY += gravity * dt;
    position.y += velocityY * dt;

    if (velocityY < -100) {
      angle = -pi / 6;
    } else if (velocityY > 100) {
      angle += 1.5 * dt;
      if (angle > pi / 2) angle = pi / 2;
    }
  }
  
  bool checkCollision(double pipeX, double pipeTopHeight, double pipeGap) {
    // Hitbox adjustment
    final birdHitbox = size * 0.6; 
    
    final birdX = position.x;
    final birdY = position.y;
    
    final birdLeft = birdX - birdHitbox.x / 2;
    final birdRight = birdX + birdHitbox.x / 2;
    final birdTop = birdY - birdHitbox.y / 2;
    final birdBottom = birdY + birdHitbox.y / 2;
    
    const pipeWidth = 52.0;
    final pipeLeft = pipeX;
    final pipeRight = pipeX + pipeWidth;
    
    if (birdRight > pipeLeft && birdLeft < pipeRight) {
       if (birdTop < pipeTopHeight || birdBottom > pipeTopHeight + pipeGap) {
         return true;
       }
    }
    return false;
  }
}
