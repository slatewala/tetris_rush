import 'dart:math';
import 'package:flutter/material.dart';
import 'piece.dart';
import '../services/sound_service.dart';
import '../services/score_service.dart';

enum GameState { idle, playing, stageComplete, gameOver }

class ClearedRow {
  final int row;
  double flashProgress; // 0..1, used for flash animation
  ClearedRow(this.row, [this.flashProgress = 0.0]);
}

class TetrisGame extends ChangeNotifier {
  static const int cols = 10;
  static const int rows = 20;

  // Grid: 0 = empty, positive int = color index (1-7 maps to PieceType)
  late List<List<int>> grid;

  Piece? activePiece;
  Piece? nextPiece;
  final Random _random = Random();
  final SoundService _sound = SoundService();
  final ScoreService _scoreService = ScoreService();

  GameState state = GameState.idle;

  int stage = 1;
  int score = 0;
  int totalLinesCleared = 0;
  int stageLinesCleared = 0;
  int targetLines = 0;
  double timeLimit = 0;
  double timeRemaining = 0;

  // Line clear animation
  List<ClearedRow> animatingRows = [];
  bool isAnimating = false;

  // Multi-clear text display
  String? clearText;
  double clearTextTimer = 0;

  // Stage complete overlay
  double stageCompleteTimer = 0;
  static const double stageCompleteDuration = 1.5;

  // Auto-fall timing
  double _fallTimer = 0;
  double _fallInterval = 0.8;

  // Warning sound cooldown
  bool _warningSoundPlayed = false;

  int get highScore => _scoreService.highScore;
  int get highStage => _scoreService.highStage;

  TetrisGame() {
    grid = List.generate(rows, (_) => List.filled(cols, 0));
  }

  Future<void> init() async {
    await _scoreService.load();
    await _sound.init();
  }

  void startGame() {
    grid = List.generate(rows, (_) => List.filled(cols, 0));
    stage = 1;
    score = 0;
    totalLinesCleared = 0;
    stageLinesCleared = 0;
    animatingRows = [];
    isAnimating = false;
    clearText = null;
    clearTextTimer = 0;
    stageCompleteTimer = 0;
    _warningSoundPlayed = false;
    _setupStage();
    _spawnNext();
    _spawnPiece();
    state = GameState.playing;
    notifyListeners();
  }

  void _setupStage() {
    targetLines = min(2 + stage, 20);
    timeLimit = max(60.0 - stage * 2.0, 20.0);
    timeRemaining = timeLimit;
    stageLinesCleared = 0;
    _fallInterval = max(0.8 - (stage - 1) * 0.03, 0.15);
    _warningSoundPlayed = false;
  }

  void _spawnNext() {
    final types = PieceType.values;
    nextPiece = Piece(type: types[_random.nextInt(types.length)]);
  }

  void _spawnPiece() {
    activePiece = nextPiece ?? Piece(type: PieceType.values[_random.nextInt(7)]);
    activePiece!.x = (cols - activePiece!.size) ~/ 2;
    activePiece!.y = 0;
    activePiece!.rotation = 0;
    _spawnNext();
    _fallTimer = 0;

    // Check if spawn position is blocked
    if (!canPlace(activePiece!, activePiece!.x, activePiece!.y)) {
      // Try one row up
      activePiece!.y = -1;
      if (!canPlace(activePiece!, activePiece!.x, activePiece!.y)) {
        _gameOver();
      }
    }
  }

  bool canPlace(Piece piece, int px, int py) {
    for (final rc in piece.cells) {
      final r = rc[0] + py;
      final c = rc[1] + px;
      if (c < 0 || c >= cols || r >= rows) return false;
      if (r < 0) continue; // Allow above board
      if (grid[r][c] != 0) return false;
    }
    return true;
  }

  void update(double dt) {
    if (state == GameState.stageComplete) {
      stageCompleteTimer -= dt;
      if (stageCompleteTimer <= 0) {
        stage++;
        _setupStage();
        state = GameState.playing;
      }
      notifyListeners();
      return;
    }

    if (state != GameState.playing) return;

    // Clear text timer
    if (clearText != null) {
      clearTextTimer -= dt;
      if (clearTextTimer <= 0) {
        clearText = null;
      }
    }

    // Line clear animation
    if (isAnimating) {
      bool done = true;
      for (final cr in animatingRows) {
        cr.flashProgress += dt / 0.2; // 200ms flash
        if (cr.flashProgress < 1.0) done = false;
      }
      if (done) {
        _collapseRows();
        isAnimating = false;
        _spawnPiece();
      }
      notifyListeners();
      return;
    }

    // Stage timer
    timeRemaining -= dt;
    if (timeRemaining <= 10 && !_warningSoundPlayed) {
      _warningSoundPlayed = true;
      _sound.play('warning');
    }
    if (timeRemaining <= 0) {
      timeRemaining = 0;
      _gameOver();
      notifyListeners();
      return;
    }

    // Auto-fall
    if (activePiece != null) {
      _fallTimer += dt;
      if (_fallTimer >= _fallInterval) {
        _fallTimer = 0;
        _moveDown();
      }
    }

    notifyListeners();
  }

  void _moveDown() {
    if (activePiece == null) return;
    if (canPlace(activePiece!, activePiece!.x, activePiece!.y + 1)) {
      activePiece!.y++;
    } else {
      _lockPiece();
    }
  }

  void moveLeft() {
    if (state != GameState.playing || activePiece == null || isAnimating) return;
    if (canPlace(activePiece!, activePiece!.x - 1, activePiece!.y)) {
      activePiece!.x--;
      notifyListeners();
    }
  }

  void moveRight() {
    if (state != GameState.playing || activePiece == null || isAnimating) return;
    if (canPlace(activePiece!, activePiece!.x + 1, activePiece!.y)) {
      activePiece!.x++;
      notifyListeners();
    }
  }

  void rotateCW() {
    if (state != GameState.playing || activePiece == null || isAnimating) return;
    final piece = activePiece!;
    final oldRot = piece.rotation;
    final newRot = (oldRot + 1) % 4;

    // Try each wall kick offset
    final kicks = piece.getKickOffsets(oldRot, newRot);
    for (final kick in kicks) {
      final testX = piece.x + kick[0];
      final testY = piece.y - kick[1]; // SRS uses inverted Y for kicks
      piece.rotation = newRot;
      if (canPlace(piece, testX, testY)) {
        piece.x = testX;
        piece.y = testY;
        _sound.play('tap');
        notifyListeners();
        return;
      }
    }
    // All kicks failed — revert
    piece.rotation = oldRot;
  }

  void hardDrop() {
    if (state != GameState.playing || activePiece == null || isAnimating) return;
    while (canPlace(activePiece!, activePiece!.x, activePiece!.y + 1)) {
      activePiece!.y++;
    }
    _lockPiece();
    notifyListeners();
  }

  int getGhostY() {
    if (activePiece == null) return 0;
    int gy = activePiece!.y;
    while (canPlace(activePiece!, activePiece!.x, gy + 1)) {
      gy++;
    }
    return gy;
  }

  void _lockPiece() {
    if (activePiece == null) return;
    final colorIdx = PieceType.values.indexOf(activePiece!.type) + 1;
    for (final rc in activePiece!.absoluteCells) {
      final r = rc[0];
      final c = rc[1];
      if (r >= 0 && r < rows && c >= 0 && c < cols) {
        grid[r][c] = colorIdx;
      }
    }
    _sound.play('tick');
    activePiece = null;

    // Check for line clears
    final fullRows = <int>[];
    for (int r = 0; r < rows; r++) {
      if (grid[r].every((cell) => cell != 0)) {
        fullRows.add(r);
      }
    }

    if (fullRows.isNotEmpty) {
      _sound.play('correct');
      final count = fullRows.length;
      totalLinesCleared += count;
      stageLinesCleared += count;
      score += count * count * 100; // bonus for multi-clears

      // Set clear text
      if (count == 2) {
        clearText = 'DOUBLE!';
        clearTextTimer = 1.0;
      } else if (count == 3) {
        clearText = 'TRIPLE!';
        clearTextTimer = 1.0;
      } else if (count >= 4) {
        clearText = 'TETRIS!';
        clearTextTimer = 1.5;
        _sound.play('levelup');
      }

      // Start animation
      animatingRows = fullRows.map((r) => ClearedRow(r)).toList();
      isAnimating = true;
    } else {
      _spawnPiece();
    }

    // Check stage completion
    if (stageLinesCleared >= targetLines) {
      _sound.play('success');
      state = GameState.stageComplete;
      stageCompleteTimer = stageCompleteDuration;
    }
  }

  void _collapseRows() {
    // Sort rows top to bottom so removal works correctly
    final rowIndices = animatingRows.map((cr) => cr.row).toList()..sort();
    for (final r in rowIndices.reversed) {
      grid.removeAt(r);
      grid.insert(0, List.filled(cols, 0));
    }
    animatingRows = [];
  }

  void _gameOver() {
    state = GameState.gameOver;
    _sound.play('fail');
    _scoreService.save(score, stage);
    activePiece = null;
    notifyListeners();
  }

  Color? getCellColor(int row, int col) {
    final idx = grid[row][col];
    if (idx == 0) return null;
    return Piece.pieceColors[PieceType.values[idx - 1]];
  }
}
