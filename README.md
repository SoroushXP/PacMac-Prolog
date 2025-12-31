# 🎮 Prolog PacMan Game

A fully-featured text-based PacMan game implemented entirely in Prolog! Features intelligent ghost AI, power-ups, collision detection, and win/lose conditions.

## 📋 Prerequisites

You need **SWI-Prolog** installed on your system:

- **SWI-Prolog** (required) - Download from [https://www.swi-prolog.org/](https://www.swi-prolog.org/)

### Installing SWI-Prolog

**Windows:**
1. Download the installer from [SWI-Prolog Downloads](https://www.swi-prolog.org/download/stable)
2. Run the installer and follow the prompts
3. Make sure to add SWI-Prolog to your PATH

**macOS:**
```bash
brew install swi-prolog
```

**Linux (Ubuntu/Debian):**
```bash
sudo apt-get install swi-prolog
```

## 🚀 How to Run the Game

### Method 1: Interactive Mode (Recommended)

1. Open a terminal/command prompt
2. Navigate to the game directory:
   ```bash
   cd path/to/PacMac-Prolog
   ```
3. Start the Prolog interpreter and load the game:
   ```bash
   swipl pacman.pl
   ```
4. Start playing:
   ```prolog
   ?- play.
   ```

### Method 2: Direct Execution

```bash
swipl -g play pacman.pl
```

## 🧪 Running Tests

The game includes a comprehensive test suite with 36 automated tests:

```bash
swipl -g run_all_tests -t halt test_pacman.pl
```

This tests all game mechanics including:
- Maze structure and walls
- PacMan and ghost movement
- Pellet collection and scoring
- Collision detection
- Win/lose conditions
- Ghost AI behavior

## 🎯 Game Objective

- **Eat all the pellets (.)** scattered around the maze to win
- **Avoid the ghosts (G)** - touching them costs you a life
- **Collect power pellets (O)** to temporarily become invincible and eat ghosts!

## 🕹️ Controls

| Key | Action |
|-----|--------|
| `w` | Move Up |
| `s` | Move Down |
| `a` | Move Left |
| `d` | Move Right |
| `q` | Quit Game |

Press Enter after each key to confirm your move.

## 🗺️ Game Symbols

| Symbol | Meaning |
|--------|---------|
| `#` | Wall (cannot pass through) |
| `.` | Pellet (10 points) |
| `O` | Power Pellet (50 points + power mode) |
| `P` | PacMan (you!) |
| `C` | PacMan in Power Mode |
| `G` | Ghost (avoid!) |
| `~` | Scared Ghost (can be eaten) |

## 📊 Scoring

- **Regular Pellet:** 10 points
- **Power Pellet:** 50 points
- **Eating a Ghost:** 200 points

## 🎲 Game Mechanics

### Lives
- You start with **3 lives**
- Touching a ghost (when not in power mode) costs 1 life
- Game over when all lives are lost

### Power Mode
- Collecting a power pellet activates **Power Mode**
- During Power Mode (lasts ~10 turns):
  - Ghosts turn into `~` and flee from you
  - You can eat ghosts for bonus points
  - Eaten ghosts respawn at the center

### Ghost AI
- **2 intelligent ghosts** chase PacMan using Manhattan distance pathfinding
- Ghosts always move toward PacMan, choosing the optimal direction each turn
- In Power Mode, ghosts reverse behavior and flee from PacMan
- If a ghost has no valid moves, it stays in place

### Death & Respawn
- When PacMan touches a ghost, you lose 1 life
- PacMan respawns at the starting position (center of maze)
- All ghosts also respawn at their starting positions
- Game continues until you run out of lives or collect all pellets

## 🏆 Winning the Game

Eat all pellets (`.`) and power pellets (`O`) on the map to win!

## ❌ Losing the Game

Lose all 3 lives by colliding with ghosts (when not in power mode).

## 🗺️ The Maze

```
###############
#O...........O#
#.###.###.###.#
#.#.........#.#
#.#.#######.#.#
#.....G.G.....#   <- Ghosts start here
#.#.#.....#.#.#
#.#...P...#.#.#   <- PacMan starts here
#.#.#.....#.#.#
#.............#
#.###.###.###.#
#O...........O#   <- Power pellets in corners
#.###.###.###.#
#.............#
###############
```

## 💡 Tips

1. Plan your route to collect pellets efficiently
2. Save power pellets for when ghosts are close
3. Use corners and turns to evade ghosts
4. In power mode, hunt down the ghosts for 200 bonus points each!
5. Ghosts respawn after being eaten, so don't get trapped!
6. Both ghosts will chase you - watch out for pincer attacks!

## 🔧 Troubleshooting

**"swipl not found"**
- Ensure SWI-Prolog is installed and added to your PATH
- On Windows, restart your terminal after installation

**Display looks garbled**
- Make sure your terminal supports basic ASCII characters
- Try resizing your terminal window to at least 40x20 characters
- Use a monospace font in your terminal

**Ghosts not appearing**
- Make sure you're running the latest version of the game
- Run the test suite to verify game logic: `swipl -g run_all_tests -t halt test_pacman.pl`

**Game runs too fast/slow**
- The game is turn-based and waits for your input between turns

## 📁 Project Files

| File | Description |
|------|-------------|
| `pacman.pl` | Main game file (~450 lines of Prolog) |
| `test_pacman.pl` | Automated test suite (36 tests) |
| `README.md` | This documentation file |

## 🔬 Technical Details

The game demonstrates several Prolog programming concepts:

- **Dynamic predicates** - Game state stored as assertable/retractable facts
- **Recursive algorithms** - Ghost AI pathfinding and game loop
- **Pattern matching** - Input handling and move validation
- **Backtracking** - Finding valid moves in the maze
- **List processing** - Pellet initialization and ghost management
- **Modular design** - Separate predicates for each game mechanic

### Key Predicates

| Predicate | Purpose |
|-----------|---------|
| `play/0` | Main entry point - starts the game |
| `init_game/0` | Initializes all game state |
| `move_pacman/1` | Handles PacMan movement |
| `move_ghosts/0` | Updates all ghost positions |
| `check_ghost_collision/0` | Detects PacMan-ghost collisions |
| `check_win/0` | Checks if all pellets are collected |

## 🎉 Have Fun!

Enjoy playing Prolog PacMan!

---
*Created with Prolog - The Logic Programming Language*

