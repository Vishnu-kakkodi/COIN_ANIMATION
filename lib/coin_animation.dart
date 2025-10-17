// coin_animation.dart
import 'package:flutter/material.dart';
import 'dart:math' as math;

class CoinAnimationOverlay extends StatefulWidget {
  final Offset startPosition;
  final Offset endPosition;
  final VoidCallback? onAnimationComplete;
  final int coinCount;

  const CoinAnimationOverlay({
    super.key,
    required this.startPosition,
    required this.endPosition,
    this.onAnimationComplete,
    this.coinCount = 16,
  });

  @override
  State<CoinAnimationOverlay> createState() => _CoinAnimationOverlayState();
}

class _CoinAnimationOverlayState extends State<CoinAnimationOverlay>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _progressAnimations;
  late List<Animation<double>> _rotationAnimations;
  late List<Animation<double>> _scaleAnimations;
  late List<CoinPath> _coinPaths;

  @override
  void initState() {
    super.initState();
    print('CoinAnimationOverlay initialized with ${widget.coinCount} coins');
    print('Start: ${widget.startPosition}, End: ${widget.endPosition}');
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _controllers = [];
    _progressAnimations = [];
    _rotationAnimations = [];
    _scaleAnimations = [];
    _coinPaths = [];

    for (int i = 0; i < widget.coinCount; i++) {
      // Stagger the start times
      final delay = i * 100; // 100ms delay between coins

      final controller = AnimationController(
        duration: const Duration(milliseconds: 1200),
        vsync: this,
      );

      // Progress along the path
      final progressAnimation = Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(CurvedAnimation(parent: controller, curve: Curves.easeInOut));

      // Rotation animation for coin flip effect
      final rotationAnimation = Tween<double>(
        begin: 0.0,
        end: 4 * math.pi, // 2 full rotations
      ).animate(CurvedAnimation(parent: controller, curve: Curves.linear));

      // Scale animation - start small, grow, then shrink at end
      final scaleAnimation = TweenSequence<double>([
        TweenSequenceItem(
          tween: Tween<double>(
            begin: 0.3,
            end: 1.0,
          ).chain(CurveTween(curve: Curves.easeOut)),
          weight: 30,
        ),
        TweenSequenceItem(
          tween: Tween<double>(begin: 1.0, end: 1.0),
          weight: 50,
        ),
        TweenSequenceItem(
          tween: Tween<double>(
            begin: 1.0,
            end: 0.2,
          ).chain(CurveTween(curve: Curves.easeIn)),
          weight: 20,
        ),
      ]).animate(controller);

      // Create a unique curved path for each coin
      final coinPath = CoinPath(
        start: widget.startPosition,
        end: widget.endPosition,
        variation: i, // Different curve for each coin
      );

      _controllers.add(controller);
      _progressAnimations.add(progressAnimation);
      _rotationAnimations.add(rotationAnimation);
      _scaleAnimations.add(scaleAnimation);
      _coinPaths.add(coinPath);

      // Start animation with delay
      Future.delayed(Duration(milliseconds: delay), () {
        if (mounted) {
          print('Starting coin $i animation');
          controller.forward();
        }
      });
    }

    // Complete callback when last animation finishes
    _controllers.last.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onAnimationComplete?.call();
        if (mounted) {
          Navigator.of(context).pop();
        }
      }
    });
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: List.generate(widget.coinCount, (index) {
          return AnimatedBuilder(
            animation: Listenable.merge([
              _progressAnimations[index],
              _rotationAnimations[index],
              _scaleAnimations[index],
            ]),
            builder: (context, child) {
              final progress = _progressAnimations[index].value;
              final rotation = _rotationAnimations[index].value;
              final scale = _scaleAnimations[index].value;

              final position = _coinPaths[index].getPosition(progress);

              return Positioned(
                left: position.dx - 15, // Center the coin (30px width / 2)
                top: position.dy - 15, // Center the coin (30px height / 2)
                child: Transform.scale(
                  scale: scale,
                  child: Transform.rotate(
                    angle: rotation,
                    child: const CoinWidget(),
                  ),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}

class CoinPath {
  final Offset start;
  final Offset end;
  final int variation;
  late final List<Offset> _controlPoints;

  CoinPath({required this.start, required this.end, required this.variation}) {
    _generateControlPoints();
  }

  void _generateControlPoints() {
    final random = math.Random(variation);

    // Calculate midpoint
    final midX = (start.dx + end.dx) / 2;
    final midY = (start.dy + end.dy) / 2;

    // Add some randomness to create different paths
    final offsetX = (random.nextDouble() - 0.5) * 100; // ±50px variation
    final heightVariation = random.nextDouble() * 150 + 100; // 100-250px height

    // Create an arc that goes up then down
    final controlPoint1 = Offset(
      start.dx + (midX - start.dx) * 0.3 + offsetX,
      start.dy - heightVariation,
    );

    final controlPoint2 = Offset(
      start.dx + (midX - start.dx) * 0.7 + offsetX,
      start.dy - heightVariation * 0.7,
    );

    _controlPoints = [start, controlPoint1, controlPoint2, end];
  }

  Offset getPosition(double t) {
    // Use cubic Bezier curve for smooth trajectory
    return _calculateBezierPoint(t, _controlPoints);
  }

  Offset _calculateBezierPoint(double t, List<Offset> points) {
    final double u = 1 - t;
    final double tt = t * t;
    final double uu = u * u;
    final double uuu = uu * u;
    final double ttt = tt * t;

    final double x =
        uuu * points[0].dx +
        3 * uu * t * points[1].dx +
        3 * u * tt * points[2].dx +
        ttt * points[3].dx;

    final double y =
        uuu * points[0].dy +
        3 * uu * t * points[1].dy +
        3 * u * tt * points[2].dy +
        ttt * points[3].dy;

    return Offset(x, y);
  }
}

class CoinWidget extends StatelessWidget {
  const CoinWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [
            Color(0xFFFFE44B), // Vivid gold highlight
            Color(0xFFCF9D3F), // Warm gold base
            Color(0xFF8A6F30), // Antique gold shadow
          ],
          stops: [0.0, 0.7, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 4,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: const Center(
        child: Text(
          '\$',
          style: TextStyle(
            color: Color(0xFF8D6E63),
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}

// Extension to help with position calculations
extension GlobalKeyExtension on GlobalKey {
  Offset? get globalOffset {
    final RenderBox? renderBox =
        currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      return renderBox.localToGlobal(Offset.zero);
    }
    return null;
  }

  Size? get size {
    final RenderBox? renderBox =
        currentContext?.findRenderObject() as RenderBox?;
    return renderBox?.size;
  }
}

// Helper function to trigger the animation
class CoinAnimationHelper {
  static void startCoinAnimation({
    required BuildContext context,
    required GlobalKey buttonKey,
    required GlobalKey walletKey,
    VoidCallback? onComplete,
    int coinCount = 16,
  }) {
    print('Starting coin animation...');

    // Add a small delay to ensure widgets are fully rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculatePositionsAndAnimate(
        context: context,
        buttonKey: buttonKey,
        walletKey: walletKey,
        onComplete: onComplete,
        coinCount: coinCount,
      );
    });
  }

  static void _calculatePositionsAndAnimate({
    required BuildContext context,
    required GlobalKey buttonKey,
    required GlobalKey walletKey,
    VoidCallback? onComplete,
    int coinCount = 16,
  }) {
    // Try multiple methods to get accurate positions
    Offset? startPosition;
    Offset? endPosition;

    // Method 1: Using GlobalKey extension
    final buttonOffset = buttonKey.globalOffset;
    final buttonSize = buttonKey.size;
    final walletOffset = walletKey.globalOffset;
    final walletSize = walletKey.size;

    if (buttonOffset != null && buttonSize != null) {
      startPosition = Offset(
        buttonOffset.dx + buttonSize.width / 2,
        buttonOffset.dy + buttonSize.height / 2,
      );
    }

    if (walletOffset != null && walletSize != null) {
      endPosition = Offset(
        walletOffset.dx + walletSize.width / 2,
        walletOffset.dy + walletSize.height / 2,
      );
    }

    // Method 2: Direct RenderBox approach (fallback)
    if (startPosition == null || endPosition == null) {
      print('Using fallback position calculation');

      final RenderBox? buttonBox =
          buttonKey.currentContext?.findRenderObject() as RenderBox?;
      final RenderBox? walletBox =
          walletKey.currentContext?.findRenderObject() as RenderBox?;

      if (buttonBox != null) {
        final buttonPos = buttonBox.localToGlobal(Offset.zero);
        startPosition = Offset(
          buttonPos.dx + buttonBox.size.width / 2,
          buttonPos.dy + buttonBox.size.height / 2,
        );
      }

      if (walletBox != null) {
        final walletPos = walletBox.localToGlobal(Offset.zero);
        endPosition = Offset(
          walletPos.dx + walletBox.size.width / 2,
          walletPos.dy + walletBox.size.height / 2,
        );
      }
    }

    // Method 3: Manual calculation based on typical AppBar layout
    if (endPosition == null) {
      print('Using manual AppBar position calculation');
      final screenSize = MediaQuery.of(context).size;
      final appBarHeight = kToolbarHeight;

      // Estimate wallet position in AppBar
      // Typically: right side - notification icon (48px) - some padding
      endPosition = Offset(
        screenSize.width - 100, // Approximate wallet center position
        appBarHeight / 2 +
            MediaQuery.of(context).padding.top, // AppBar center + status bar
      );
    }

    // Fallback start position if still null
    if (startPosition == null) {
      final screenSize = MediaQuery.of(context).size;
      startPosition = Offset(
        screenSize.width / 2,
        screenSize.height * 0.6, // Approximate center-bottom area
      );
    }

    print('Final positions - Start: $startPosition, End: $endPosition');

    // Ensure we have valid positions
    if (startPosition != null && endPosition != null) {
      _showAnimation(
        context,
        startPosition,
        endPosition,
        coinCount,
        onComplete,
      );
    } else {
      print('Could not determine positions for animation');
      onComplete?.call(); // Still call completion callback
    }
  }

  static void _showAnimation(
    BuildContext context,
    Offset startPosition,
    Offset endPosition,
    int coinCount,
    VoidCallback? onComplete,
  ) {
    print('Showing animation overlay');
    print('Animation path: $startPosition -> $endPosition');

    // Show overlay with animation
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      builder: (context) => CoinAnimationOverlay(
        startPosition: startPosition,
        endPosition: endPosition,
        onAnimationComplete: () {
          print('Animation overlay completed');
          onComplete?.call();
        },
        coinCount: coinCount,
      ),
    );
  }
}
