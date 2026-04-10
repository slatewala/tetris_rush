import 'dart:math';
import 'package:flutter/material.dart';
import '../game/tetris_game.dart';
import '../game/piece.dart';

class HudWidget extends StatelessWidget {
  final TetrisGame game;

  const HudWidget({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        children: [
          // Top bar: stage, timer, score
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Stage
              _buildInfoBox('STAGE', '${game.stage}', Colors.cyan),
              // Timer
              _buildTimerWidget(),
              // Score
              _buildInfoBox('SCORE', '${game.score}', Colors.amber),
            ],
          ),
          const SizedBox(height: 8),
          // Target progress bar
          _buildTargetBar(),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _buildInfoBox(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: TextStyle(
            color: color.withAlpha(180),
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildTimerWidget() {
    final seconds = game.timeRemaining.ceil();
    final isWarning = game.timeRemaining <= 10;
    final color = isWarning ? Colors.red : Colors.white;

    return Column(
      children: [
        Text(
          'TIME',
          style: TextStyle(
            color: color.withAlpha(180),
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        Text(
          '${seconds}s',
          style: TextStyle(
            color: color,
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildTargetBar() {
    final progress = game.targetLines > 0
        ? (game.stageLinesCleared / game.targetLines).clamp(0.0, 1.0)
        : 0.0;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Clear ${game.targetLines} lines',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
            Text(
              '${game.stageLinesCleared} / ${game.targetLines}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: const Color(0xFF2A2A4A),
            valueColor: AlwaysStoppedAnimation<Color>(
              progress >= 1.0 ? Colors.green : Colors.cyan,
            ),
          ),
        ),
      ],
    );
  }
}

class NextPieceWidget extends StatelessWidget {
  final Piece? piece;

  const NextPieceWidget({super.key, this.piece});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF4A4A6A)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'NEXT',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: 60,
            height: 60,
            child: CustomPaint(
              painter: _NextPiecePainter(piece),
            ),
          ),
        ],
      ),
    );
  }
}

class _NextPiecePainter extends CustomPainter {
  final Piece? piece;

  _NextPiecePainter(this.piece);

  @override
  void paint(Canvas canvas, Size size) {
    if (piece == null) return;
    final p = piece!;
    final shape = Piece.pieceShapes[p.type]![0]; // rotation 0
    final gridSize = shape.length;
    final cellSize = min(size.width, size.height) / gridSize;
    final color = p.color;

    // Center the piece
    // Find bounding box of actual cells
    int minR = gridSize, maxR = 0, minC = gridSize, maxC = 0;
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < shape[r].length; c++) {
        if (shape[r][c] == 1) {
          if (r < minR) minR = r;
          if (r > maxR) maxR = r;
          if (c < minC) minC = c;
          if (c > maxC) maxC = c;
        }
      }
    }
    final pWidth = (maxC - minC + 1) * cellSize;
    final pHeight = (maxR - minR + 1) * cellSize;
    final ox = (size.width - pWidth) / 2 - minC * cellSize;
    final oy = (size.height - pHeight) / 2 - minR * cellSize;

    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < shape[r].length; c++) {
        if (shape[r][c] == 1) {
          final rect = Rect.fromLTWH(
            ox + c * cellSize + 1,
            oy + r * cellSize + 1,
            cellSize - 2,
            cellSize - 2,
          );
          canvas.drawRect(rect, Paint()..color = color);
          // Highlight
          canvas.drawRect(
            Rect.fromLTWH(rect.left, rect.top, rect.width, 2),
            Paint()..color = Color.lerp(color, Colors.white, 0.4)!,
          );
          canvas.drawRect(
            Rect.fromLTWH(rect.left, rect.top, 2, rect.height),
            Paint()..color = Color.lerp(color, Colors.white, 0.4)!,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _NextPiecePainter old) =>
      old.piece?.type != piece?.type;
}
