import 'package:flame/components.dart';

class Ground extends PositionComponent with HasGameReference {
  Sprite? groundSprite;
  double scrollX = 0;
  final double scrollSpeed = 150; // Same as pipe speed usually
  final double groundHeight = 100;

  Ground() : super(priority: 10); // Render above pipes? Pipes usually go behind ground.
  // Actually pipes go behind ground. So Ground priority should be higher than Pipe.

  @override
  Future<void> onLoad() async {
    final image = await game.images.load('floor.png');
    groundSprite = Sprite(image);
    
    // Set size to full screen width + buffer for scrolling?
    // We just render as many tiles as needed.
    // The component size itself can be screen width and ground height.
    size = Vector2(game.size.x, groundHeight);
    position = Vector2(0, game.size.y - groundHeight);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (groundSprite == null) return;
    
    scrollX += scrollSpeed * dt;
    
    // Reset scrollX when it exceeds tile width to simulate infinite scrolling without large numbers
    final tileWidth = groundSprite!.srcSize.x;
    if (scrollX >= tileWidth) {
      scrollX -= tileWidth;
    }
  }

  @override
  void render(canvas) {
    if (groundSprite == null) return;

    final tileWidth = groundSprite!.srcSize.x;
    // We render enough tiles to cover the screen
    final numTiles = (size.x / tileWidth).ceil() + 1;

    for (int i = 0; i < numTiles; i++) {
      groundSprite!.render(
        canvas,
        position: Vector2(i * tileWidth - scrollX, 0),
        size: Vector2(tileWidth, groundHeight),
      );
    }
  }
  
  void reset() {
    scrollX = 0;
  }
  
  double get topY => position.y;
}
