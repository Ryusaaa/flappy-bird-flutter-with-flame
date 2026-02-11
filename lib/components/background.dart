import 'package:flame/components.dart';
import 'package:flame/parallax.dart';

enum BackgroundTheme { day, night }

class ParallaxBackground extends ParallaxComponent with HasGameReference {
  final BackgroundTheme theme;

  ParallaxBackground({required this.theme});

  @override
  Future<void> onLoad() async {
    final imageName = theme == BackgroundTheme.day ? 'background.png' : 'background_night.png';
    final image = await game.images.load(imageName);
    
    parallax = Parallax([
      ParallaxLayer(
        ParallaxImage(
          image,
          fill: LayerFill.height, 
        ),
        velocityMultiplier: Vector2(0.5, 0), 
      ),
    ]);
  }
}
