import 'dart:math';
import 'package:flutter/material.dart';
import '../game/tetris_game.dart';

class TetrisPainter extends CustomPainter {
  final TetrisGame game;

  TetrisPainter(this.game);

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width / TetrisGame.cols;
    final cellH = size.height / TetrisGame.rows;
    final cellSize = min(cellW, cellH);

    final boardW = cellSize * TetrisGame.cols;
    final boardH = cellSize * TetrisGame.rows;
    final offsetX = (size.width - boardW) / 2;
    final offsetY = (size.height - boardH) / 2;

    // Background
    canvas.drawRect(
      Rect.fromLTWH(offsetX, offsetY, boardW, boardH),
      Paint()..color = const Color(0xFF1A1A2E),
    );

    // Grid lines
    final gridPaint = Paint()
      ..color = const Color(0xFF2A2A4A)
      ..strokeWidth = 0.5;

    for (int c = 0; c <= TetrisGame.cols; c++) {
      final x = offsetX + c * cellSize;
      canvas.drawLine(Offset(x, offsetY), Offset(x, offsetY + boardH), gridPaint);
    }
    for (int r = 0; r <= TetrisGame.rows; r++) {
      final y = offsetY + r * cellSize;
      canvas.drawLine(Offset(offsetX, y), Offset(offsetX + boardW, y), gridPaint);
    }

    // Locked cells
    for (int r = 0; r < TetrisGame.rows; r++) {
      for (int c = 0; c < TetrisGame.cols; c++) {
        final color = game.getCellColor(r, c);
        if (color != null) {
          // Check if this row is animating (flash white)
          bool flashing = false;
          for (final cr in game.animatingRows) {
            if (cr.row == r) {
              flashing = true;
              final t = cr.flashProgress.clamp(0.0, 1.0);
              final flashColor = Color.lerp(color, Colors.white, (1.0 - t));
              _drawBlock(canvas, offsetX + c * cellSize, offsetY + r * cellSize,
                  cellSize, flashColor ?? Colors.white);
              break;
            }
          }
          if (!flashing) {
            _drawBlock(canvas, offsetX + c * cellSize, offsetY + r * cellSize,
                cellSize, color);
          }
        }
      }
    }

    // Ghost piece
    if (game.activePiece != null && !game.isAnimating) {
      final ghostY = game.getGhostY();
      final piece = game.activePiece!;
      final ghostColor = piece.color.withAlpha(64);
      for (final rc in piece.cells) {
        final r = rc[0] + ghostY;
        final c = rc[1] + piece.x;
        if (r >= 0 && r < TetrisGame.rows && c >= 0 && c < TetrisGame.cols) {
          _drawBlock(canvas, offsetX + c * cellSize, offsetY + r * cellSize,
              cellSize, ghostColor);
        }
      }
    }

    // Active piece
    if (game.activePiece != null && !game.isAnimating) {
      final piece = game.activePiece!;
      for (final rc in piece.absoluteCells) {
        final r = rc[0];
        final c = rc[1];
        if (r >= 0 && r < TetrisGame.rows && c >= 0 && c < TetrisGame.cols) {
          _drawBlock(canvas, offsetX + c * cellSize, offsetY + r * cellSize,
              cellSize, piece.color);
        }
      }
    }

    // Board border
    canvas.drawRect(
      Rect.fromLTWH(offsetX, offsetY, boardW, boardH),
      Paint()
        ..color = const Color(0xFF4A4A6A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  void _drawBlock(Canvas canvas, double x, double y, double size, Color color) {
    final rect = Rect.fromLTWH(x + 1, y + 1, size - 2, size - 2);

    // Base color fill
    canvas.drawRect(rect, Paint()..color = color);

    // 3D highlight (top-left)
    final highlightPaint = Paint()
      ..color = Color.lerp(color, Colors.white, 0.4)!;
    canvas.drawRect(
      Rect.fromLTWH(x + 1, y + 1, size - 2, 3),
      highlightPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(x + 1, y + 1, 3, size - 2),
      highlightPaint,
    );

    // 3D shadow (bottom-right)
    final shadowPaint = Paint()
      ..color = Color.lerp(color, Colors.black, 0.4)!;
    canvas.drawRect(
      Rect.fromLTWH(x + 1, y + size - 4, size - 2, 3),
      shadowPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(x + size - 4, y + 1, 3, size - 2),
      shadowPaint,
    );

    // Inner shine
    final shineRect = Rect.fromLTWH(x + 4, y + 4, size - 10, size - 10);
    if (shineRect.width > 0 && shineRect.height > 0) {
      canvas.drawRect(
        shineRect,
        Paint()..color = Color.lerp(color, Colors.white, 0.15)!,
      );
    }
  }

  @override
  bool shouldRepaint(covariant TetrisPainter oldDelegate) => true;
}
