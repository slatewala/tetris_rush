import 'package:flutter/material.dart';
import '../services/score_service.dart';

class StartScreen extends StatelessWidget {
  final VoidCallback onStart;
  final ScoreService scoreService;

  const StartScreen({
    super.key,
    required this.onStart,
    required this.scoreService,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0F0F23), Color(0xFF1A1A3E)],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Title
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFF00FFFF), Color(0xFF9B59B6)],
                ).createShader(bounds),
                child: const Text(
                  'TETRIS',
                  style: TextStyle(
                    fontSize: 52,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 8,
                    height: 1,
                  ),
                ),
              ),
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFFE74C3C), Color(0xFFE67E22)],
                ).createShader(bounds),
                child: const Text(
                  'RUSH',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 12,
                    height: 1,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'INFINITE STAGES',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white38,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 48),
              // High scores
              if (scoreService.highScore > 0) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(13),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withAlpha(26)),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'BEST',
                        style: TextStyle(
                          color: Colors.white38,
                          fontSize: 10,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Score: ${scoreService.highScore}',
                        style: const TextStyle(
                          color: Colors.amber,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Stage: ${scoreService.highStage}',
                        style: const TextStyle(
                          color: Colors.cyan,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 36),
              ],
              // Play button
              GestureDetector(
                onTap: onStart,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 48,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00FFFF), Color(0xFF0088AA)],
                    ),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00FFFF).withAlpha(77),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Text(
                    'PLAY',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F0F23),
                      letterSpacing: 4,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 48),
              // Controls hint
              const Column(
                children: [
                  Text(
                    'CONTROLS',
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 10,
                      letterSpacing: 2,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Swipe Left/Right = Move',
                    style: TextStyle(color: Colors.white24, fontSize: 12),
                  ),
                  Text(
                    'Swipe Down = Hard Drop',
                    style: TextStyle(color: Colors.white24, fontSize: 12),
                  ),
                  Text(
                    'Tap = Rotate',
                    style: TextStyle(color: Colors.white24, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
