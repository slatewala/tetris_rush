import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'game/tetris_game.dart';
import 'services/score_service.dart';
import 'services/sound_service.dart';
import 'ui/start_screen.dart';
import 'ui/game_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  final scoreService = ScoreService();
  await scoreService.load();
  await SoundService().init();

  runApp(TetrisRushApp(scoreService: scoreService));
}

class TetrisRushApp extends StatelessWidget {
  final ScoreService scoreService;

  const TetrisRushApp({super.key, required this.scoreService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tetris Rush',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F0F23),
        fontFamily: 'monospace',
      ),
      home: TetrisRushHome(scoreService: scoreService),
    );
  }
}

class TetrisRushHome extends StatefulWidget {
  final ScoreService scoreService;

  const TetrisRushHome({super.key, required this.scoreService});

  @override
  State<TetrisRushHome> createState() => _TetrisRushHomeState();
}

class _TetrisRushHomeState extends State<TetrisRushHome> {
  final TetrisGame _game = TetrisGame();
  bool _showGame = false;

  @override
  void initState() {
    super.initState();
    _game.init();
  }

  @override
  void dispose() {
    _game.dispose();
    super.dispose();
  }

  void _startGame() {
    _game.startGame();
    setState(() {
      _showGame = true;
    });
  }

  void _backToMenu() {
    setState(() {
      _showGame = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showGame) {
      return Scaffold(
        body: GameScreen(
          game: _game,
          onBackToMenu: _backToMenu,
        ),
      );
    }
    return Scaffold(
      body: StartScreen(
        onStart: _startGame,
        scoreService: widget.scoreService,
      ),
    );
  }
}
