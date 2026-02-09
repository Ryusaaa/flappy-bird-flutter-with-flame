import 'package:flame/components.dart';

class Pipe extends PositionComponent with HasGameReference {
  Sprite? pipeSprite;
  double pipeX;
  final double topHeight;
  final double gapSize;
  bool scored = false;
  final double speed = 150;
  final double pipeWidth = 52;

  Pipe({
    required this.pipeX,
    required this.topHeight,
    required this.gapSize,
  }) : super(priority: 5); // Lower priority than Ground (10)

  @override
  Future<void> onLoad() async {
    final image = await game.images.load('pipe.png');
    pipeSprite = Sprite(image);
  }

  @override
  void render(canvas) {
    super.render(canvas);

    if (pipeSprite == null) return;

    final screenHeight = game.size.y;

    // Draw top pipe (flipped)
    // We want the pipe cap to be at the bottom of the top pipe.
    // If we just scale(-1, -1), it flips around center.
    // Let's use src/dst rects or manual transforms.
    
    // Top pipe: from 0 to topHeight
    // We want the bottom part of the texture to be at topHeight.
    // The texture is: Cap is at top, Body is below.
    // Check pipe.png usually: Cap is at top.
    // So for top pipe (hanging down), we need to flip it vertically.
    // If we flip vertically, Cap becomes at bottom. That's what we want for the top pipe.
    
    canvas.save();
    // Translate to top-left of the top pipe's position
    canvas.translate(pipeX, 0);
    
    // Draw top pipe
    // We limit the height to topHeight.
    // If we just stretch it, it looks bad. We should tile or crop.
    // For simplicity, let's stretch OR crop. 
    // Standard Flappy Bird uses stretching for the body, but usually the pipe is fixed length with recurring pattern.
    // Let's just draw it flipped.
    
    // Flip context around the horizontal axis at topHeight/2? No.
    // Easier: Draw it normally but scaled Y = -1, and position shifted.
    
    canvas.save();
    canvas.translate(0, topHeight);
    canvas.scale(1, -1);
    pipeSprite!.render(
      canvas,
      position: Vector2(0, 0),
      size: Vector2(pipeWidth, topHeight), // This stretches the pipe. Ideally we crop.
      // But 'pipe.png' might be just the pipe head + some body.
      // If we stretch, the head gets stretched.
      // We should really draw the head and then the body.
      // Assuming naive implementation for now as per previous code.
    );
    canvas.restore();
    
    // Bottom pipe
    final bottomPipeTop = topHeight + gapSize;
    final bottomPipeHeight = screenHeight - bottomPipeTop - 100; // 100 is ground height
    
    if (bottomPipeHeight > 0) {
      pipeSprite!.render(
        canvas,
        position: Vector2(0, bottomPipeTop),
        size: Vector2(pipeWidth, bottomPipeHeight),
      );
    }
    
    canvas.restore();
  }

  @override
  void update(double dt) {
    super.update(dt);
    pipeX -= speed * dt;
  }

  bool isOffScreen() {
    return pipeX < -pipeWidth;
  }
}
