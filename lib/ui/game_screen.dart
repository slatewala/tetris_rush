import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../game/tetris_game.dart';
import 'tetris_painter.dart';
import 'hud.dart';

class GameScreen extends StatefulWidget {
  final TetrisGame game;
  final VoidCallback onBackToMenu;

  const GameScreen({
    super.key,
    required this.game,
    required this.onBackToMenu,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  Duration _lastTick = Duration.zero;

  // Gesture tracking
  Offset? _dragStart;
  bool _dragHandled = false;
  static const double _swipeThreshold = 20.0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _ticker.start();
    widget.game.addListener(_onGameUpdate);
  }

  void _onTick(Duration elapsed) {
    if (_lastTick == Duration.zero) {
      _lastTick = elapsed;
      return;
    }
    final dt = (elapsed - _lastTick).inMicroseconds / 1000000.0;
    _lastTick = elapsed;
    widget.game.update(dt);
  }

  void _onGameUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _ticker.dispose();
    widget.game.removeListener(_onGameUpdate);
    super.dispose();
  }

  void _onPanStart(DragStartDetails details) {
    _dragStart = details.localPosition;
    _dragHandled = false;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_dragStart == null || _dragHandled) return;
    final delta = details.localPosition - _dragStart!;

    if (delta.dx.abs() > _swipeThreshold && delta.dx.abs() > delta.dy.abs()) {
      if (delta.dx < 0) {
        widget.game.moveLeft();
      } else {
        widget.game.moveRight();
      }
      _dragStart = details.localPosition;
      _dragHandled = true;
      // Reset to allow repeated swipes
      Future.delayed(const Duration(milliseconds: 80), () {
        _dragHandled = false;
        _dragStart = details.localPosition;
      });
    } else if (delta.dy > _swipeThreshold && delta.dy.abs() > delta.dx.abs()) {
      widget.game.hardDrop();
      _dragHandled = true;
    }
  }

  void _onTap() {
    widget.game.rotateCW();
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0F0F23), Color(0xFF1A1A3E)],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // HUD
            HudWidget(game: game),
            // Game board + next piece
            Expanded(
              child: Stack(
                children: [
                  // Board area with gestures
                  Row(
                    children: [
                      // Left spacer
                      const SizedBox(width: 8),
                      // Board
                      Expanded(
                        child: GestureDetector(
                          onPanStart: _onPanStart,
                          onPanUpdate: _onPanUpdate,
                          onTap: _onTap,
                          behavior: HitTestBehavior.opaque,
                          child: CustomPaint(
                            painter: TetrisPainter(game),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                      // Right panel: next piece
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 8,
                          right: 8,
                          top: 8,
                        ),
                        child: Column(
                          children: [
                            NextPieceWidget(piece: game.nextPiece),
                            const SizedBox(height: 12),
                            // Lines counter
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1A1A2E),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFF4A4A6A),
                                ),
                              ),
                              child: Column(
                                children: [
                                  const Text(
                                    'LINES',
                                    style: TextStyle(
                                      color: Colors.white38,
                                      fontSize: 9,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                  Text(
                                    '${game.totalLinesCleared}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  // Clear text overlay
                  if (game.clearText != null)
                    Center(
                      child: Text(
                        game.clearText!,
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Colors.cyan.withAlpha(200),
                              blurRadius: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  // Stage Complete overlay
                  if (game.state == GameState.stageComplete)
                    Container(
                      color: Colors.black54,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'STAGE COMPLETE!',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                color: Colors.green,
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Stage ${game.stage} cleared',
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  // Game Over overlay
                  if (game.state == GameState.gameOver)
                    Container(
                      color: Colors.black87,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'GAME OVER',
                              style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.w900,
                                color: Colors.red,
                                letterSpacing: 4,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Stage ${game.stage}',
                              style: const TextStyle(
                                fontSize: 20,
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Score: ${game.score}',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.amber,
                              ),
                            ),
                            Text(
                              'Lines: ${game.totalLinesCleared}',
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.white54,
                              ),
                            ),
                            const SizedBox(height: 32),
                            GestureDetector(
                              onTap: () => widget.game.startGame(),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF00FFFF),
                                      Color(0xFF0088AA),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: const Text(
                                  'PLAY AGAIN',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0F0F23),
                                    letterSpacing: 2,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            GestureDetector(
                              onTap: widget.onBackToMenu,
                              child: const Text(
                                'MENU',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white38,
                                  letterSpacing: 2,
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
          ],
        ),
      ),
    );
  }
}
