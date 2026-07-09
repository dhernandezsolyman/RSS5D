
# Real Soccer Simulator 5D — RSS5D Lab

A simulation-first prototype for an idle/evolution soccer sandbox.

The goal is not to build the full game yet.

The goal is to build a small custom match/evolution engine where players, teams, traits, training, and environments can eventually produce emergent soccer stories.

## Current milestone

Build a visible 3v3 match sandbox:

- 3 blue players vs 3 red players

- 1 ball

- simple movement

- simple possession

- simple pass/dribble/shoot choices

- match log

- readable outcomes

The first sandbox is now runnable. It simulates a three-minute match at 5x
speed, with data-driven 3v3 teams, possession, passing, dribbling, shooting,
goals, a match clock, score, and event log. Players and the ball are rendered
as placeholder circles.

## Run

Requires Godot 4. The project currently validates against Godot 4.7.

```bash
./scripts/run_dev.sh
```

Or open `project.godot` in the Godot editor and press Run Project.

Run the deterministic simulation check with:

```bash
godot --headless --path . --script res://tests/test_match_sandbox.gd
```

## Architecture

- `engine/` — generic game-loop, rendering, input, physics, math, debug helpers

- `simulation/` — soccer/evolution/world simulation systems

- `game/` — Godot scenes, UI, saves, data, assets

- `docs/` — design and architecture notes

- `tools/` — future custom tools

- `tests/` — deterministic headless simulation checks

- `scripts/` — local helper scripts

## Match sandbox boundaries

- `simulation/` owns all soccer state and decisions. Its match classes are
  `RefCounted` data/services and do not draw nodes.
- `engine/rendering/match_renderer.gd` only reads `MatchState` and draws it.
- `game/scenes/match_sandbox.gd` wires the simulation to the renderer, HUD,
  and log.
- Player/team content lives in `game/data/*.json`.

Training, evolution, leagues, saves, multiplayer, menus, and final art remain
outside this milestone.

