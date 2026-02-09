import 'dart:math';

import 'package:flame/components.dart';

class Bird extends SpriteAnimationComponent with HasGameReference {
  double velocityY = 0;
  final double gravity = 1200;
  final double jumpForce = -350; // Tweaked jump force
  bool isDead = false;
  
  Bird() : super(size: Vector2(34, 24), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    final image = await game.images.load('bird.png');
    // 2 frames, side by side. 17x12 each.
    final sprites = [
      Sprite(image, srcPosition: Vector2(0, 0), srcSize: Vector2(17, 12)),
      Sprite(image, srcPosition: Vector2(17, 0), srcSize: Vector2(17, 12)),
    ];
    
    animation = SpriteAnimation.spriteList(
      sprites,
      stepTime: 0.1,
    );
    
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
