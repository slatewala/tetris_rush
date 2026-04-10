import 'package:shared_preferences/shared_preferences.dart';

class ScoreService {
  static final ScoreService _instance = ScoreService._internal();
  factory ScoreService() => _instance;
  ScoreService._internal();

  static const String _highScoreKey = 'tetris_rush_high_score';
  static const String _highStageKey = 'tetris_rush_high_stage';

  int _highScore = 0;
  int _highStage = 0;

  int get highScore => _highScore;
  int get highStage => _highStage;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _highScore = prefs.getInt(_highScoreKey) ?? 0;
    _highStage = prefs.getInt(_highStageKey) ?? 0;
  }

  Future<void> save(int score, int stage) async {
    bool changed = false;
    if (score > _highScore) {
      _highScore = score;
      changed = true;
    }
    if (stage > _highStage) {
      _highStage = stage;
      changed = true;
    }
    if (changed) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_highScoreKey, _highScore);
      await prefs.setInt(_highStageKey, _highStage);
    }
  }
}
