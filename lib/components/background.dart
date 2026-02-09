import 'package:flame/components.dart';
import 'package:flame/parallax.dart';

class ParallaxBackground extends ParallaxComponent with HasGameReference {
  @override
  Future<void> onLoad() async {
    final image = await game.images.load('background.png');
    
    parallax = Parallax([
      ParallaxLayer(
        ParallaxImage(
          image,
          fill: LayerFill.height, // Scale to fit height
        ),
        velocityMultiplier: Vector2(0.5, 0), // Slower than foreground
      ),
    ]);
  }
}
