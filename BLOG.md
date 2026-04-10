# Tetris Rush: Classic Block-Stacking With a Clock Strapped to Every Stage

**Clear 5 lines in 56 seconds. Clear 7 lines in 50 seconds. Clear 12 lines in 36 seconds. The grid from the last stage is still there, half-filled with the debris of your survival. The pieces are falling faster. The clock is always running.**

Tetris Rush takes the universally understood language of falling tetrominoes and wraps it in a stage-based survival format. Every stage gives you a target number of lines to clear and a time limit to do it. Beat the target, and the next stage begins -- same grid, harder numbers, less time. Fail, and the tower of blocks you have been building becomes your monument.

---

## The Stage System

Each stage is defined by two parameters:

**Target Lines:** `min(2 + stage, 20)` -- starts at 3 lines for stage 1 and increases by one per stage, capping at 20.

**Time Limit:** `max(60.0 - stage * 2.0, 20.0)` -- starts at 58 seconds for stage 1, decreasing by 2 seconds per stage, flooring at 20 seconds.

| Stage | Target Lines | Time Limit (s) | Lines per Second Needed |
|-------|-------------|----------------|------------------------|
| 1     | 3           | 58.0           | 0.05 |
| 5     | 7           | 50.0           | 0.14 |
| 10    | 12          | 40.0           | 0.30 |
| 15    | 17          | 30.0           | 0.57 |
| 20    | 20          | 20.0           | 1.00 |
| 21+   | 20          | 20.0           | 1.00 |

The lines-per-second column tells the real story. Early stages are relaxed: clear a line every 20 seconds and you are fine. By stage 15, you need a line every 1.8 seconds. At stage 20 and beyond, the demands plateau at one line per second for 20 seconds straight. That is tetris-tournament pace with no warm-up.

---

## The Grid Persists

This is the defining design decision. When you complete a stage, the grid does not reset. Whatever blocks remain from your previous stage are still there when the next one begins. This means sloppy play accumulates. A few misplaced pieces in stage 3 create awkward gaps that haunt you in stage 7. Conversely, clean play compounds: a well-maintained grid gives you more room to maneuver in later stages.

The grid is 10 columns by 20 rows -- standard Tetris dimensions. Cells are either empty (0) or filled with a color index (1-7) corresponding to the piece type that placed them.

---

## The Seven Tetrominoes

All seven standard pieces are present, each with its assigned color:

| Piece | Shape | Color | Hex Code |
|-------|-------|-------|----------|
| I     | Four in a row | Cyan | `#00FFFF` |
| O     | 2x2 square | Yellow | `#FFFF00` |
| T     | T-shape | Purple | `#9B59B6` |
| S     | S-skew | Green | `#2ECC71` |
| Z     | Z-skew | Red | `#E74C3C` |
| L     | L-shape | Orange | `#E67E22` |
| J     | Reverse L | Blue | `#3498DB` |

Pieces are selected randomly from the full set. The next piece is always visible in the preview, giving you one piece of lookahead for planning.

---

## SRS Rotation

Tetris Rush implements the Super Rotation System (SRS), the official rotation standard used in modern Tetris games. Each piece stores four rotation states (0-3), and rotating clockwise cycles through them.

The critical feature of SRS is **wall kicks**. When a rotation would place the piece in an illegal position (overlapping walls or existing blocks), the game tries up to five alternative positions (kick offsets) before giving up. This allows the famous techniques that experienced players rely on: T-spins, I-piece tucks against walls, and last-second rotations into tight gaps.

The I-piece has its own kick table, separate from the J/L/S/T/Z pieces, because its long shape requires different offsets. The O-piece (square) has no kicks -- it is symmetric in all rotations.

| Piece | Rotation States | Wall Kick Tests |
|-------|----------------|----------------|
| I     | 4              | 5 per rotation (I-specific offsets) |
| O     | 4 (identical)  | 1 (no kick needed) |
| J/L/S/T/Z | 4         | 5 per rotation (standard offsets) |

---

## Controls

The control scheme is designed for touch:

- **Swipe left/right:** Move piece horizontally
- **Swipe down or tap drop zone:** Hard drop (piece instantly falls to the lowest valid position and locks)
- **Tap rotate button:** Clockwise rotation with SRS wall kicks

Hard drop is the primary vertical movement. There is no soft drop -- pieces auto-fall at the current interval, and hard drop commits instantly. This keeps the pace fast and the decision space clear: position horizontally, rotate if needed, drop.

---

## Fall Speed

Pieces auto-fall at an interval that decreases with each stage:

```
fallInterval = max(0.8 - (stage - 1) * 0.03, 0.15)
```

| Stage | Fall Interval (s) | Rows per Second |
|-------|------------------|----------------|
| 1     | 0.80             | 1.25 |
| 5     | 0.68             | 1.47 |
| 10    | 0.53             | 1.89 |
| 15    | 0.38             | 2.63 |
| 22+   | 0.15             | 6.67 |

At stage 22 and beyond, pieces fall at 6.67 rows per second. With a 20-row grid, a piece reaches the bottom in 3 seconds if you do nothing. This is where hard drop becomes essential -- you cannot afford to wait for pieces to fall naturally.

---

## Line Clears and Scoring

When a row is completely filled, it flashes white for 200 milliseconds, then collapses. Rows above shift down to fill the gap. Multiple rows can clear simultaneously, and the game rewards this:

| Lines Cleared | Points | Display Text |
|--------------|--------|-------------|
| 1            | 100    | (none) |
| 2            | 400    | DOUBLE! |
| 3            | 900    | TRIPLE! |
| 4            | 1,600  | TETRIS! |

The scoring formula is `lines * lines * 100` -- a quadratic bonus for multi-clears. A Tetris (4-line clear) is worth 16 times a single line clear. This heavily incentivizes building flat surfaces and waiting for I-pieces rather than clearing lines one at a time.

Multi-clear text displays for 1.0 seconds (1.5 for a Tetris) and is accompanied by distinct sound cues. A Tetris triggers the level-up sound on top of the standard clear sound.

Cleared lines count toward both the stage target and the overall total. Your total score and total lines cleared persist across stages.

---

## The Time Pressure

A warning sound plays when the timer drops below 10 seconds. It fires once per stage -- no repeating alarm, just a single alert that the clock is getting critical. The timer is visible on the HUD alongside the stage number, target lines, and lines cleared.

If the timer reaches zero, the game ends regardless of your grid state. If your grid fills to the top (a new piece cannot spawn), the game also ends. Both conditions lead to the same game-over screen showing your final score and highest stage reached.

---

## Stage Transitions

When you clear enough lines to meet the stage target, the game enters a 1.5-second "Stage Complete" overlay. During this pause, the next stage's parameters are calculated, but the grid remains untouched. After the overlay, play resumes immediately with the new fall speed and new targets. The transition is brief enough to maintain momentum but long enough to let you breathe.

---

## Ghost Piece

A ghost piece shows where the active piece will land if hard-dropped. The game calculates this by scanning downward from the current position until the piece can no longer move lower. This preview is essential for accurate hard drops, especially at high fall speeds where you need to drop immediately after positioning.

---

## Strategy Tips

1. **Keep the grid flat.** The persistent grid is your greatest asset and your greatest liability. Every column should be roughly the same height. Deep wells and tall peaks both limit your options in future stages.

2. **Leave a column for Tetrises.** The classic strategy: keep one column (ideally column 1 or 10) empty and wait for I-pieces to score 4-line clears. The quadratic scoring makes this far more efficient than clearing singles.

3. **Use the stage transition to plan.** The 1.5-second overlay is not just celebration -- it is thinking time. Scan the grid, identify problem areas, and plan your first few placements of the next stage.

4. **Hard drop early, hard drop often.** At later stages, pieces fall so fast that horizontal positioning is the bottleneck. The moment your piece is in the right column with the right rotation, drop it. Do not wait for it to descend.

5. **Prioritize clearing over scoring in late stages.** When you need 20 lines in 20 seconds, you cannot afford to wait for Tetrises. Clear doubles and triples. Clear singles if you must. The goal is meeting the stage target, not maximizing points.

6. **Watch the next piece.** The single-piece preview is your only lookahead. If the next piece is an I, you might want to leave a well open. If it is an O, you might want to fill that gap now.

7. **The 10-second warning is your signal to shift strategy.** When you hear the warning, count your remaining lines. If you need 5 more lines with 10 seconds left, switch to maximum-speed placement. Precision gives way to throughput.

---

## Why It Grabs You

Tetris Rush solves the one problem that classic Tetris has: the early game is boring. By wrapping each session in escalating stage targets and a ticking clock, the game eliminates the slow-build phase entirely. From stage 1, you are playing against a deadline. By stage 5, you are racing. By stage 15, you are in a full sprint with debris accumulating from every previous stage.

The persistent grid is the masterstroke. In classic Tetris, every game starts clean. In Tetris Rush, every stage starts with the consequences of the last one. Good play is rewarded with a manageable grid; sloppy play is punished with an unrecoverable mess. It transforms Tetris from a pure reflex game into a long-horizon strategy game where every placement echoes forward through future stages.

---

## Built With

| Component | Technology |
|-----------|-----------|
| Framework | Flutter |
| Grid | 10x20 integer matrix (0 = empty, 1-7 = piece color) |
| Pieces | 7 standard tetrominoes (`PieceType` enum) with 4 rotation states each |
| Rotation | SRS wall kicks with separate I-piece and standard kick tables |
| Rendering | CustomPainter for grid, active piece, ghost piece, and animations |
| State | ChangeNotifier (`TetrisGame`) with `GameState` enum |
| Scoring | Quadratic: `lines^2 * 100` |
| Animation | 200ms line-clear flash, 1.5s stage-complete overlay |
| Audio | `SoundService` with tap, tick, correct, warning, success, fail, level-up |
| Persistence | `ScoreService` for high score and high stage |
| Input | Swipe left/right, swipe down/tap for hard drop, tap for rotate |

---

Tetris Rush does not reinvent Tetris. It asks the question nobody thought to ask: what if Tetris never let you start over? The blocks remember everything. So should you.
