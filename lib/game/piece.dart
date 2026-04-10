import 'package:flutter/material.dart';

enum PieceType { I, O, T, S, Z, L, J }

class Piece {
  final PieceType type;
  int rotation; // 0..3
  int x; // column of top-left of bounding box
  int y; // row of top-left of bounding box

  Piece({
    required this.type,
    this.rotation = 0,
    this.x = 0,
    this.y = 0,
  });

  Piece copy() {
    return Piece(type: type, rotation: rotation, x: x, y: y);
  }

  Color get color => pieceColors[type]!;

  List<List<int>> get shape => pieceShapes[type]![rotation];

  int get size => shape.length;

  /// Returns list of (row, col) offsets for filled cells relative to (y, x).
  List<List<int>> get cells {
    final result = <List<int>>[];
    final s = shape;
    for (int r = 0; r < s.length; r++) {
      for (int c = 0; c < s[r].length; c++) {
        if (s[r][c] == 1) {
          result.add([r, c]);
        }
      }
    }
    return result;
  }

  /// Absolute board positions: [row, col].
  List<List<int>> get absoluteCells {
    return cells.map((rc) => [rc[0] + y, rc[1] + x]).toList();
  }

  static List<List<int>> _rotate90(List<List<int>> matrix) {
    final n = matrix.length;
    final result = List.generate(n, (_) => List.filled(n, 0));
    for (int r = 0; r < n; r++) {
      for (int c = 0; c < n; c++) {
        result[c][n - 1 - r] = matrix[r][c];
      }
    }
    return result;
  }

  static List<List<List<int>>> _buildRotations(List<List<int>> base) {
    final rotations = <List<List<int>>>[base];
    var current = base;
    for (int i = 0; i < 3; i++) {
      current = _rotate90(current);
      rotations.add(current);
    }
    return rotations;
  }

  static final Map<PieceType, Color> pieceColors = {
    PieceType.I: const Color(0xFF00FFFF), // cyan
    PieceType.O: const Color(0xFFFFFF00), // yellow
    PieceType.T: const Color(0xFF9B59B6), // purple
    PieceType.S: const Color(0xFF2ECC71), // green
    PieceType.Z: const Color(0xFFE74C3C), // red
    PieceType.L: const Color(0xFFE67E22), // orange
    PieceType.J: const Color(0xFF3498DB), // blue
  };

  static final Map<PieceType, List<List<List<int>>>> pieceShapes = {
    PieceType.I: _buildRotations([
      [0, 0, 0, 0],
      [1, 1, 1, 1],
      [0, 0, 0, 0],
      [0, 0, 0, 0],
    ]),
    PieceType.O: _buildRotations([
      [1, 1],
      [1, 1],
    ]),
    PieceType.T: _buildRotations([
      [0, 1, 0],
      [1, 1, 1],
      [0, 0, 0],
    ]),
    PieceType.S: _buildRotations([
      [0, 1, 1],
      [1, 1, 0],
      [0, 0, 0],
    ]),
    PieceType.Z: _buildRotations([
      [1, 1, 0],
      [0, 1, 1],
      [0, 0, 0],
    ]),
    PieceType.L: _buildRotations([
      [0, 0, 1],
      [1, 1, 1],
      [0, 0, 0],
    ]),
    PieceType.J: _buildRotations([
      [1, 0, 0],
      [1, 1, 1],
      [0, 0, 0],
    ]),
  };

  /// SRS wall kick data for J/L/S/T/Z pieces.
  static const Map<String, List<List<int>>> wallKickData = {
    '0>1': [[0, 0], [-1, 0], [-1, 1], [0, -2], [-1, -2]],
    '1>0': [[0, 0], [1, 0], [1, -1], [0, 2], [1, 2]],
    '1>2': [[0, 0], [1, 0], [1, -1], [0, 2], [1, 2]],
    '2>1': [[0, 0], [-1, 0], [-1, 1], [0, -2], [-1, -2]],
    '2>3': [[0, 0], [1, 0], [1, 1], [0, -2], [1, -2]],
    '3>2': [[0, 0], [-1, 0], [-1, -1], [0, 2], [-1, 2]],
    '3>0': [[0, 0], [-1, 0], [-1, -1], [0, 2], [-1, 2]],
    '0>3': [[0, 0], [1, 0], [1, 1], [0, -2], [1, -2]],
  };

  /// SRS wall kick data for I piece.
  static const Map<String, List<List<int>>> wallKickDataI = {
    '0>1': [[0, 0], [-2, 0], [1, 0], [-2, -1], [1, 2]],
    '1>0': [[0, 0], [2, 0], [-1, 0], [2, 1], [-1, -2]],
    '1>2': [[0, 0], [-1, 0], [2, 0], [-1, 2], [2, -1]],
    '2>1': [[0, 0], [1, 0], [-2, 0], [1, -2], [-2, 1]],
    '2>3': [[0, 0], [2, 0], [-1, 0], [2, 1], [-1, -2]],
    '3>2': [[0, 0], [-2, 0], [1, 0], [-2, -1], [1, 2]],
    '3>0': [[0, 0], [1, 0], [-2, 0], [1, -2], [-2, 1]],
    '0>3': [[0, 0], [-1, 0], [2, 0], [-1, 2], [2, -1]],
  };

  List<List<int>> getKickOffsets(int fromRot, int toRot) {
    final key = '$fromRot>$toRot';
    if (type == PieceType.I) {
      return wallKickDataI[key] ?? [[0, 0]];
    }
    if (type == PieceType.O) {
      return [[0, 0]];
    }
    return wallKickData[key] ?? [[0, 0]];
  }
}
